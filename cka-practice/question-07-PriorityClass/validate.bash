#!/usr/bin/env bash
set -euo pipefail
CKA_PROJECT_ROOT="${CKA_PROJECT_ROOT:-$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)}"
fail() { echo "FAIL: $*" >&2; exit 1; }
echo "Validating exercise 07"
kubectl get priorityclass high-priority -o json | python3 -c 'import json,sys,subprocess; p=json.load(sys.stdin); assert p.get("globalDefault") is False, "must not be global default"; classes=json.loads(subprocess.check_output(["kubectl","get","priorityclass","-o","json"],text=True))["items"]; values=[x["value"] for x in classes if x["metadata"]["name"] not in ("system-cluster-critical","system-node-critical","high-priority") and not x.get("globalDefault",False)]; assert values and p["value"]==max(values)-1, "high-priority must be one less than the highest pre-existing user priority"'
[[ "$(kubectl get deployment busybox-logger -n priority -o jsonpath='{.spec.template.spec.priorityClassName}')" == high-priority ]] || fail "busybox-logger does not use high-priority"

echo "PASS: exercise 07 outcomes verified"
