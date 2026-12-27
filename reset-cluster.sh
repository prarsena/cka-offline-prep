#!/usr/bin/env bash
set -euo pipefail

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
case "${1:-}" in
  --yes) DO_RESET=1 ;;
  --check) DO_RESET=0 ;;
  *)
  echo "This destroys all Kubernetes workloads and cluster state on cka-cp, cka-w1, and cka-w2." >&2
  echo "Lima VMs, cka-base, and cached images are retained." >&2
  echo "Check offline prerequisites: ./reset-cluster.sh --check" >&2
  echo "Perform the reset explicitly: ./reset-cluster.sh --yes" >&2
  exit 2
  ;;
esac
[[ $# -eq 1 ]] || { echo "Usage: ./reset-cluster.sh [--check|--yes]" >&2; exit 2; }

export KUBECONFIG="${KUBECONFIG:-$HOME/.kube/cka-config}"
for node in cka-cp cka-w1 cka-w2; do
  status="$(limactl list --format '{{.Name}} {{.Status}}' | awk -v n="$node" '$1 == n {print $2}')"
  [[ "$status" == "Running" ]] || {
    echo "Refusing reset: $node is not running. Start the existing Lima cluster first." >&2
    exit 1
  }
done
[[ -s "$PROJECT_ROOT/flannel.yaml" ]] || { echo "Missing local Flannel manifest: $PROJECT_ROOT/flannel.yaml" >&2; exit 1; }

KUBERNETES_VERSION="$(limactl shell cka-cp kubeadm version -o short)"
CP_IMAGES="$(limactl shell cka-cp kubeadm config images list --kubernetes-version="$KUBERNETES_VERSION")"
FLANNEL_IMAGES="$(awk '/^[[:space:]]*image:[[:space:]]*/ {sub(/^[[:space:]]*image:[[:space:]]*/, ""); gsub(/["\047]/, ""); print}' "$PROJECT_ROOT/flannel.yaml" | sort -u)"
echo "Checking cached Kubernetes $KUBERNETES_VERSION and Flannel images before changing cluster state..."
for node in cka-cp cka-w1 cka-w2; do
  while IFS= read -r image; do
    [[ -n "$image" ]] || continue
    if [[ "$node" == cka-cp || "$image" == *"/kube-proxy:"* || "$image" == *"/pause:"* ]]; then
      limactl shell "$node" sudo crictl --runtime-endpoint unix:///run/containerd/containerd.sock inspecti "$image" >/dev/null 2>&1 || {
        echo "Refusing reset: required cached image $image is missing on $node." >&2
        exit 1
      }
    fi
  done <<< "$CP_IMAGES"
  while IFS= read -r image; do
    [[ -n "$image" ]] || continue
    limactl shell "$node" sudo crictl --runtime-endpoint unix:///run/containerd/containerd.sock inspecti "$image" >/dev/null 2>&1 || {
      echo "Refusing reset: required cached Flannel image $image is missing on $node." >&2
      exit 1
    }
  done <<< "$FLANNEL_IMAGES"
done
if [[ "$DO_RESET" -eq 0 ]]; then
  echo "Offline reset preflight passed. No cluster state was changed."
  exit 0
fi

echo "Resetting Kubernetes state on existing Lima nodes; VM disks and cached container images are retained."
limactl shell cka-cp sudo kubeadm reset --force
for node in cka-w1 cka-w2; do
  limactl shell "$node" sudo kubeadm reset --force
done
for node in cka-cp cka-w1 cka-w2; do
  limactl shell "$node" sudo bash -c '
    find /etc/cni/net.d -mindepth 1 -maxdepth 1 -exec rm -rf -- {} + 2>/dev/null || true
    find /var/lib/cni -mindepth 1 -maxdepth 1 -exec rm -rf -- {} + 2>/dev/null || true
    systemctl restart containerd
  '
done

echo "Rebuilding the cluster from cached node images and the project-local Flannel manifest..."
export KUBERNETES_VERSION
"$PROJECT_ROOT/spin-up-cluster.sh"
kubectl wait --for=condition=Ready nodes --all --timeout=300s
echo "Cluster reset complete. All prior Kubernetes workloads/state were discarded; Flannel is active."
