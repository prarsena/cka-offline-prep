#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
NODES=("cka-cp" "cka-w1" "cka-w2")

configure_port_forward() {
  local node="$1"
  local config="${HOME}/.lima/${node}/lima.yaml"
  local temp

  temp="$(mktemp "${config}.XXXXXX")"
  awk '
    /^portForwards:/ { skip = 1; next }
    skip && /^[^[:space:]]/ { skip = 0 }
    !skip { print }
  ' "$config" > "$temp"

  if [[ "$node" == "cka-cp" ]]; then
    cat >> "$temp" <<'EOF'

portForwards:
  - guestIP: "0.0.0.0"
    guestPort: 6443
    hostIP: "127.0.0.1"
    hostPort: 6443
EOF
  fi

  mv "$temp" "$config"
}

echo "=== 1. Cloning from cka-base (if needed) and starting nodes ==="
for node in "${NODES[@]}"; do
  if ! limactl list -q | grep -qx "${node}"; then
    limactl clone cka-base "${node}"
  fi
  if [[ "$(limactl list --format '{{.Name}} {{.Status}}' | awk -v n="$node" '$1==n {print $2}')" != "Running" ]]; then
    configure_port_forward "$node"
    limactl start "${node}"
  fi
done

echo "=== 2. Discovering inter-VM IPs and updating /etc/hosts ==="
HOSTS_BLOCK="# BEGIN CKA-LAB\n"
CP_IP=""

for node in "${NODES[@]}"; do
  NODE_IP=$(limactl shell "${node}" hostname -I | tr ' ' '\n' | grep '^192\.168\.' | head -n 1)
  HOSTS_BLOCK+="${NODE_IP} ${node} lima-${node}\n"
  [[ "${node}" == "cka-cp" ]] && CP_IP="${NODE_IP}"
done
HOSTS_BLOCK+="# END CKA-LAB\n"

for node in "${NODES[@]}"; do
  limactl shell "${node}" sudo bash -c "
    sed -i '/# BEGIN CKA-LAB/,/# END CKA-LAB/d' /etc/hosts
    printf '${HOSTS_BLOCK}' >> /etc/hosts
  "
done

echo "=== 3. Bootstrapping Control Plane (${CP_IP} + 127.0.0.1 SAN) ==="
if ! limactl shell cka-cp sudo test -f /etc/kubernetes/admin.conf; then
  KUBERNETES_VERSION="${KUBERNETES_VERSION:-$(limactl shell cka-cp kubeadm version -o short)}"
  limactl shell cka-cp sudo kubeadm init \
    --kubernetes-version="${KUBERNETES_VERSION}" \
    --apiserver-advertise-address="${CP_IP}" \
    --apiserver-cert-extra-sans="127.0.0.1" \
    --pod-network-cidr="10.244.0.0/16" \
    --node-name="cka-cp"
fi

limactl shell cka-cp bash -c '
  mkdir -p $HOME/.kube
  sudo cp -f /etc/kubernetes/admin.conf $HOME/.kube/config
  sudo chown $(id -u):$(id -g) $HOME/.kube/config
'
if limactl shell cka-cp sudo test -f /etc/cni/net.d/10-calico.conflist; then
  echo "Calico is already configured; leaving the active CNI in place."
else
  limactl shell cka-cp kubectl apply -f - < "${SCRIPT_DIR}/flannel.yaml"
fi

echo "=== 4. Joining Worker Nodes ==="
JOIN_CMD=$(limactl shell cka-cp sudo kubeadm token create --print-join-command)
for worker in "cka-w1" "cka-w2"; do
  if ! limactl shell "${worker}" sudo test -f /etc/kubernetes/kubelet.conf; then
    limactl shell "${worker}" sudo ${JOIN_CMD} --node-name="${worker}"
  fi
done

echo "=== 5. Exporting kubeconfig to macOS host (~/.kube/cka-config) ==="
mkdir -p "${HOME}/.kube"
limactl shell cka-cp sudo cat /etc/kubernetes/admin.conf > "${HOME}/.kube/cka-config"
sed -i '' 's|https://192\.168\.[0-9.]*:6443|https://127.0.0.1:6443|g' "${HOME}/.kube/cka-config"
chmod 600 "${HOME}/.kube/cka-config"

echo ""
echo "Ready! Run: export KUBECONFIG=~/.kube/cka-config && kubectl get nodes -o wide"
