#!/usr/bin/env bash
set -euo pipefail

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
NODES=("cka-cp" "cka-w1" "cka-w2")

for asset in \
  "${PROJECT_ROOT}/offline-cache/manifests/calico/tigera-operator-v3.28.2.yaml" \
  "${PROJECT_ROOT}/offline-cache/manifests/calico/custom-resources-v3.28.2.yaml"; do
  [[ -s "$asset" ]] || {
    echo "Missing cached Calico asset: $asset" >&2
    echo "Run ./scripts/prepare-offline.sh from the project root while online." >&2
    exit 1
  }
done

echo "Replacing the local Flannel CNI with the pre-cached Calico assets..."
kubectl delete -f "${PROJECT_ROOT}/flannel.yaml" --ignore-not-found
kubectl delete namespace kube-flannel --ignore-not-found
for node in "${NODES[@]}"; do
  limactl shell "$node" sudo rm -f /etc/cni/net.d/10-flannel.conflist
done

echo "Calico manifests are ready at ./offline-cache/manifests/calico/."
echo "Use those local files to complete the exercise; no downloads are needed."
