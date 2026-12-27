#!/usr/bin/env bash
set -euo pipefail
CKA_PROJECT_ROOT="${CKA_PROJECT_ROOT:-$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)}"
fail() { echo "FAIL: $*" >&2; exit 1; }
echo "Validating exercise 12"
kubectl get service echo-service -n echo-sound -o json | python3 -c 'import json,sys; s=json.load(sys.stdin); assert s["spec"]["type"]=="NodePort", "echo-service must be NodePort"; assert any(p["port"]==8080 for p in s["spec"]["ports"]), "service port must be 8080"; assert all(p.get("nodePort",0)>0 for p in s["spec"]["ports"]), "NodePort is not allocated"'
kubectl get ingress echo -n echo-sound -o json | python3 -c 'import json,sys; i=json.load(sys.stdin); rules=i["spec"]["rules"]; assert any(r.get("host")=="example.org" and any(p.get("path")=="/echo" and p["backend"]["service"]["name"]=="echo-service" for p in r["http"]["paths"]) for r in rules), "Ingress does not route example.org/echo to echo-service"'
kubectl get endpoints echo-service -n echo-sound -o json | python3 -c 'import json,sys; e=json.load(sys.stdin); assert any(s.get("addresses") for s in e.get("subsets",[])), "echo-service has no ready endpoints"'

echo "PASS: exercise 12 outcomes verified"
