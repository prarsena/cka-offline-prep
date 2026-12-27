#!/usr/bin/env bash
set -euo pipefail
CKA_PROJECT_ROOT="${CKA_PROJECT_ROOT:-$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)}"
fail() { echo "FAIL: $*" >&2; exit 1; }
echo "Validating exercise 15"
manifest="$(limactl shell cka-cp sudo cat /etc/kubernetes/manifests/kube-apiserver.yaml)"
grep -q -- '--etcd-servers=https://127.0.0.1:2379' <<<"$manifest" || fail "kube-apiserver manifest does not use etcd client port 2379"
if grep -q -- '--etcd-servers=https://127.0.0.1:2380' <<<"$manifest"; then fail "manifest still points to peer port 2380"; fi
kubectl get nodes >/dev/null

echo "PASS: exercise 15 outcomes verified"
