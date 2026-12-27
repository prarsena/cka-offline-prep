#!/usr/bin/env bash
set -euo pipefail
CKA_PROJECT_ROOT="${CKA_PROJECT_ROOT:-$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)}"
fail() { echo "FAIL: $*" >&2; exit 1; }
echo "Validating exercise 11"
kubectl get gatewayclass nginx-class >/dev/null
kubectl get gateway web-gateway -o json | python3 -c 'import json,sys; g=json.load(sys.stdin); s=g["spec"]; assert s["gatewayClassName"]=="nginx-class", "wrong GatewayClass"; listeners=s.get("listeners",[]); assert listeners and any(l.get("hostname")=="gateway.web.k8s.local" and l.get("protocol")=="HTTPS" and l.get("port")==443 and any(ref.get("name")=="web-tls" for ref in l.get("tls",{}).get("certificateRefs",[])) for l in listeners), "Gateway must preserve the HTTPS/443 listener, hostname, and web-tls reference"'
kubectl get httproute web-route -o json | python3 -c 'import json,sys; r=json.load(sys.stdin); s=r["spec"]; assert "gateway.web.k8s.local" in s.get("hostnames",[]), "HTTPRoute hostname is wrong"; assert any(b.get("backendRefs",[{}])[0].get("name")=="web-service" for rule in s.get("rules",[]) for b in rule.get("filters",[]) if b.get("type")=="RequestRedirect") or any(ref.get("name")=="web-service" for rule in s.get("rules",[]) for ref in rule.get("backendRefs",[])), "HTTPRoute does not route to web-service"'

echo "PASS: exercise 11 outcomes verified"
