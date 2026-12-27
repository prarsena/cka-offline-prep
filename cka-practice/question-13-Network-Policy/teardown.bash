#!/usr/bin/env bash
set -euo pipefail
kubectl delete namespace frontend --ignore-not-found
kubectl delete namespace backend --ignore-not-found
for file in network-policy-1.yaml network-policy-2.yaml network-policy-3.yaml; do
  rm -f "$CKA_PROJECT_ROOT/network-policies/$file"
done
rmdir "$CKA_PROJECT_ROOT/network-policies" 2>/dev/null || true
