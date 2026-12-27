#!/usr/bin/env bash
set -euo pipefail
CKA_PROJECT_ROOT="${CKA_PROJECT_ROOT:-$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)}"
fail() { echo "FAIL: $*" >&2; exit 1; }
echo "Validating exercise 10"
kubectl get node cka-w1 -o json | python3 -c 'import json,sys; n=json.load(sys.stdin); assert any(t.get("key")=="PERMISSION" and t.get("value")=="granted" and t.get("effect")=="NoSchedule" for t in n.get("spec",{}).get("taints",[])), "required taint missing"'
kubectl get pod nginx -o json | python3 -c 'import json,sys; p=json.load(sys.stdin); s=p["spec"]; assert s.get("nodeName")=="cka-w1", "nginx is not scheduled on cka-w1"; assert any(t.get("key")=="PERMISSION" and t.get("value")=="granted" and t.get("effect")=="NoSchedule" for t in s.get("tolerations",[])), "matching toleration missing"; assert p.get("status",{}).get("phase")=="Running", "tolerating pod is not Running"'

echo "PASS: exercise 10 outcomes verified"
