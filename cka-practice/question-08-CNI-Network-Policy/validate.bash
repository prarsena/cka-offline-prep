#!/usr/bin/env bash
set -euo pipefail
CKA_PROJECT_ROOT="${CKA_PROJECT_ROOT:-$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)}"
fail() { echo "FAIL: $*" >&2; exit 1; }
echo "Validating exercise 08"
kubectl get daemonset calico-node -n calico-system >/dev/null
kubectl get deployment calico-kube-controllers -n calico-system >/dev/null
kubectl get crd networkpolicies.crd.projectcalico.org >/dev/null
kubectl get tigerastatus calico -o json | python3 -c 'import json,sys; s=json.load(sys.stdin); conditions=s.get("status",{}).get("conditions",[]); bad=[c for c in conditions if c.get("status")=="False" and c.get("type") in ("Available","Progressing")]; assert not bad, "Calico reports an unhealthy status"'

echo "PASS: exercise 08 outcomes verified"
