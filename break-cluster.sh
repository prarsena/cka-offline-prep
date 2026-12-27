#!/usr/bin/env bash
set -euo pipefail

# Verify cluster nodes are running
for node in cka-cp cka-w1 cka-w2; do
  if [[ "$(limactl list --format '{{.Name}} {{.Status}}' | awk -v n="$node" '$1==n {print $2}')" != "Running" ]]; then
    echo "Error: ${node} is not running. Run ./spin-up-cluster.sh first."
    exit 1
  fi
done

SCENARIO=$(( (RANDOM % 4) + 1 ))
ANSWER_FILE="/tmp/.cka-answer-key"

case "${SCENARIO}" in
  1)
    # Scenario 1: Worker node NotReady due to broken kubelet binary path in systemd drop-in
    limactl shell cka-w1 sudo bash -c '
      sed -i "s|/usr/bin/kubelet|/usr/local/bin/kubelet|g" /etc/systemd/system/kubelet.service.d/10-kubeadm.conf
      systemctl daemon-reload
      systemctl restart kubelet || true
    '
    TICKET="TICKET-101: Worker node 'cka-w1' is reporting NotReady in kubectl get nodes and new pods are failing to schedule onto it. Investigate and restore 'cka-w1' to Ready status."
    SOLUTION="Scenario 1 (Broken kubelet systemd drop-in on cka-w1): /etc/systemd/system/kubelet.service.d/10-kubeadm.conf points ExecStart to /usr/local/bin/kubelet instead of /usr/bin/kubelet. Fix the path, run 'systemctl daemon-reload && systemctl restart kubelet'."
    ;;

  2)
    # Scenario 2: Control plane staticPodPath altered in kubelet config.yaml
    limactl shell cka-cp sudo bash -c '
      sed -i "s|staticPodPath: /etc/kubernetes/manifests|staticPodPath: /etc/kubernetes/static-pods|g" /var/lib/kubelet/config.yaml
      systemctl restart kubelet
    '
    TICKET="TICKET-204: kubectl commands from your workstation are timing out with 'connection refused', and control plane components appear to be missing on 'cka-cp'. Restore cluster API availability."
    SOLUTION="Scenario 2 (Wrong staticPodPath on cka-cp): /var/lib/kubelet/config.yaml has staticPodPath set to /etc/kubernetes/static-pods instead of /etc/kubernetes/manifests. Fix the path and run 'systemctl restart kubelet'."
    ;;

  3)
    # Scenario 3: Wrong etcd client port inside kube-apiserver static pod manifest
    limactl shell cka-cp sudo bash -c '
      sed -i "s|--etcd-servers=https://127.0.0.1:2379|--etcd-servers=https://127.0.0.1:2380|g" /etc/kubernetes/manifests/kube-apiserver.yaml
    '
    TICKET="TICKET-309: Following a recent maintenance window on 'cka-cp', kubectl refuses all connections on port 6443. Diagnose why the API server is failing to stay up and fix it."
    SOLUTION="Scenario 3 (Bad etcd port in kube-apiserver.yaml on cka-cp): /etc/kubernetes/manifests/kube-apiserver.yaml points --etcd-servers to peer port 2380 instead of client port 2379. Fix the port to 2379; kubelet will automatically restart the static pod."
    ;;

  4)
    # Scenario 4: Mismatched API server endpoint in worker kubelet.conf
    limactl shell cka-w2 sudo bash -c '
      sed -i "s|:6443|:6444|g" /etc/kubernetes/kubelet.conf
      systemctl restart kubelet
    '
    TICKET="TICKET-412: Node 'cka-w2' stopped posting heartbeats and transitioned to NotReady, even though the kubelet service appears active. Identify the configuration mismatch and restore the node."
    SOLUTION="Scenario 4 (Mismatched API server port in kubelet.conf on cka-w2): /etc/kubernetes/kubelet.conf points to port 6444 instead of 6443. Fix the port to 6443 and run 'systemctl restart kubelet'."
    ;;
esac

# Store base64-encoded solution so you don't accidentally see it unless you decode it
echo "${SOLUTION}" | base64 > "${ANSWER_FILE}"

echo "=================================================================="
echo " A fault has been injected into your cluster!"
echo "=================================================================="
echo ""
echo "${TICKET}"
echo ""
echo "Start diagnosing with:"
echo "  export KUBECONFIG=~/.kube/cka-config"
echo "  kubectl get nodes"
echo ""
echo "Stuck? Reveal the root cause & fix with:"
echo "  base64 -d ${ANSWER_FILE} && echo ''"
echo "=================================================================="
