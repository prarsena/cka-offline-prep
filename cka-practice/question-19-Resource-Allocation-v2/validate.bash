#!/usr/bin/env bash
set -euo pipefail
CKA_PROJECT_ROOT="${CKA_PROJECT_ROOT:-$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)}"
fail() { echo "FAIL: $*" >&2; exit 1; }
echo "Validating exercise 19"
kubectl get deployment wordpress -n relative-fawn -o json | python3 -c 'import json,sys; d=json.load(sys.stdin); s=d["spec"]; assert s.get("replicas")==3, "deployment must have three replicas"; c=next(x for x in s["template"]["spec"]["containers"] if x["name"]=="wordpress"); r=c.get("resources",{}); assert r.get("requests",{}).get("cpu")=="250m", "CPU request must match the worked allocation (250m)"; assert r.get("requests",{}).get("memory")=="300Mi", "memory request must match the worked allocation (300Mi)"; assert r.get("limits",{}).get("cpu")=="300m" and r.get("limits",{}).get("memory")=="500Mi", "existing limits must remain unchanged"'
kubectl get pods -n relative-fawn -l app=wordpress -o json | python3 -c 'import json,sys; p=json.load(sys.stdin)["items"]; assert len(p)==3, "expected three WordPress pods"; assert all(x.get("status",{}).get("phase")=="Running" for x in p), "all WordPress pods must be Running"; cpu={x["spec"]["containers"][0].get("resources",{}).get("requests",{}).get("cpu") for x in p}; mem={x["spec"]["containers"][0].get("resources",{}).get("requests",{}).get("memory") for x in p}; assert len(cpu)==1 and len(mem)==1, "all replicas must have equal requests"'

echo "PASS: exercise 19 outcomes verified"
