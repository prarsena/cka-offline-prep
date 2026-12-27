#!/usr/bin/env bash
set -euo pipefail
CKA_PROJECT_ROOT="${CKA_PROJECT_ROOT:-$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)}"
fail() { echo "FAIL: $*" >&2; exit 1; }
echo "Validating exercise 16"
kubectl get deployment nodeport-deployment -n relative -o json | python3 -c 'import json,sys; d=json.load(sys.stdin); assert any(p.get("name")=="http" and p.get("containerPort")==80 and p.get("protocol","TCP")=="TCP" for c in d["spec"]["template"]["spec"]["containers"] for p in c.get("ports",[])), "deployment must expose named TCP port http/80"'
kubectl get service nodeport-service -n relative -o json | python3 -c 'import json,sys; s=json.load(sys.stdin); p=s["spec"]; assert p["type"]=="NodePort", "service is not NodePort"; assert any(x.get("port")==80 and x.get("targetPort")==80 and x.get("nodePort")==30080 and x.get("protocol","TCP")=="TCP" for x in p["ports"]), "service does not expose TCP/80 on nodePort 30080"; assert p.get("selector",{}).get("app"), "service does not select pods"'
kubectl get endpoints nodeport-service -n relative -o json | python3 -c 'import json,sys; e=json.load(sys.stdin); assert any(x.get("addresses") for x in e.get("subsets",[])), "NodePort service has no pod endpoints"'

echo "PASS: exercise 16 outcomes verified"
