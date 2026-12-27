#!/usr/bin/env bash
set -euo pipefail
BACKUP="$CKA_STATE_DIR/question-15-apiserver.yaml"
[[ -s "$BACKUP" ]] || { echo "Missing exact kube-apiserver backup: $BACKUP" >&2; exit 1; }
limactl shell cka-cp sudo tee /etc/kubernetes/manifests/kube-apiserver.yaml >/dev/null < "$BACKUP"
read -r mode owner group < "$CKA_STATE_DIR/question-15-apiserver.meta"
limactl shell cka-cp sudo chown "$owner:$group" /etc/kubernetes/manifests/kube-apiserver.yaml
limactl shell cka-cp sudo chmod "$mode" /etc/kubernetes/manifests/kube-apiserver.yaml
export KUBECONFIG="${KUBECONFIG:-$HOME/.kube/cka-config}"
for _ in $(seq 1 60); do
  if kubectl get nodes >/dev/null 2>&1; then echo "Control-plane API is healthy and the saved manifest is restored."; exit 0; fi
  sleep 2
done
echo "Manifest restored, but the API did not recover within 120 seconds; marker retained." >&2
exit 1
