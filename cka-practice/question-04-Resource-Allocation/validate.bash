#!/usr/bin/env bash
set -euo pipefail
CKA_PROJECT_ROOT="${CKA_PROJECT_ROOT:-$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)}"
fail() { echo "FAIL: $*" >&2; exit 1; }
echo "Validating exercise 04"
kubectl get deployment wordpress -o json | python3 -c 'import json,sys; d=json.load(sys.stdin); s=d["spec"]; assert s.get("replicas")==3, "deployment must have 3 replicas"; p=s["template"]["spec"]; assert p.get("initContainers"), "init container missing"; assert p.get("containers"), "main container missing"; resources=[c.get("resources",{}) for c in p["initContainers"]+p["containers"]]; assert all(r.get("requests") and r.get("limits") for r in resources), "every init/main container needs requests and limits"; assert all(r==resources[0] for r in resources), "init and main container resources differ"'
[[ "$(kubectl get deployment wordpress -o jsonpath='{.status.readyReplicas}')" == 3 ]] || fail "all three WordPress replicas must be Ready"

echo "PASS: exercise 04 outcomes verified"
