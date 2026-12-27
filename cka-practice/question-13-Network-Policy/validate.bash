#!/usr/bin/env bash
set -euo pipefail
CKA_PROJECT_ROOT="${CKA_PROJECT_ROOT:-$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)}"
fail() { echo "FAIL: $*" >&2; exit 1; }
echo "Validating exercise 13"
kubectl get networkpolicy policy-z -n backend -o json | python3 -c 'import json,sys; p=json.load(sys.stdin); s=p["spec"]; assert s.get("podSelector",{}).get("matchLabels",{}).get("app")=="backend", "policy does not select backend pods"; rules=s.get("ingress",[]); assert rules, "policy has no ingress rule"; sources=rules[0].get("from",[]); assert any("namespaceSelector" in x and "podSelector" in x for x in sources), "least-permissive policy must require both frontend namespace and pod selectors"; assert any(port.get("port")==80 and port.get("protocol","TCP")=="TCP" for port in rules[0].get("ports",[])), "policy must allow TCP/80"'

echo "PASS: exercise 13 outcomes verified"
