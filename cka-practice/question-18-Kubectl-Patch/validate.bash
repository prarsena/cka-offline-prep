#!/usr/bin/env bash
set -euo pipefail
CKA_PROJECT_ROOT="${CKA_PROJECT_ROOT:-$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)}"
fail() { echo "FAIL: $*" >&2; exit 1; }
echo "Validating exercise 18"
kubectl get deployment resource-app -n patch-ns -o json | python3 -c 'import json,sys; d=json.load(sys.stdin); s=d["spec"]; assert s.get("replicas")==2, "deployment must remain at 2 replicas"; c=next(x for x in s["template"]["spec"]["containers"] if x["name"]=="nginx"); r=c.get("resources",{}); assert r.get("limits",{}).get("cpu")=="500m", "CPU limit must be 500m"; assert r.get("limits",{}).get("memory")=="512Mi", "memory limit must be 512Mi"; assert r.get("requests",{}).get("cpu")=="100m" and r.get("requests",{}).get("memory")=="128Mi", "requests must remain 100m/128Mi"'
[[ "$(kubectl get deployment resource-app -n patch-ns -o jsonpath='{.status.readyReplicas}')" == 2 ]] || fail "both replicas are not ready"

echo "PASS: exercise 18 outcomes verified"
