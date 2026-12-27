#!/usr/bin/env bash
set -euo pipefail
taints="$(kubectl get node cka-w1 -o jsonpath='{.spec.taints[*].key}')"
if tr ' ' '\n' <<<"$taints" | grep -qx PERMISSION; then
  kubectl taint nodes cka-w1 PERMISSION=granted:NoSchedule-
fi
kubectl delete pod nginx nginx-fail --ignore-not-found
