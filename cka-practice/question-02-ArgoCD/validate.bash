#!/usr/bin/env bash
set -euo pipefail
CKA_PROJECT_ROOT="${CKA_PROJECT_ROOT:-$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)}"
fail() { echo "FAIL: $*" >&2; exit 1; }
echo "Validating exercise 02"
kubectl get namespace argocd >/dev/null
OUT="$CKA_PROJECT_ROOT/offline-cache/answers/argo-helm.yaml"
[[ -s "$OUT" ]] || fail "Expected generated manifest at $OUT"
grep -q '^kind:' "$OUT" || fail "Generated manifest contains no Kubernetes resources"
if grep -q '^kind: CustomResourceDefinition' "$OUT"; then
  fail "Manifest includes CRDs even though this task excludes them"
else
  grep_status=$?
  [[ $grep_status -eq 1 ]] || fail "Could not inspect generated manifest for CRDs"
fi

echo "PASS: exercise 02 outcomes verified"
