#!/usr/bin/env bash
set -euo pipefail
CKA_PROJECT_ROOT="${CKA_PROJECT_ROOT:-$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)}"
fail() { echo "FAIL: $*" >&2; exit 1; }
echo "Validating exercise 17"
kubectl get configmap nginx-config -n nginx-static -o json | python3 -c 'import json,sys; c=json.load(sys.stdin); text=c.get("data",{}).get("nginx.conf",""); assert "TLSv1.3" in text, "TLSv1.3 is not enabled"; assert "TLSv1.2" not in text, "TLSv1.2 must be disabled"'
kubectl get secret nginx-tls -n nginx-static >/dev/null
kubectl get service nginx-static -n nginx-static >/dev/null
grep -Eq '^127\.0\.0\.1[[:space:]]+ckaquestion\.k8s\.local([[:space:]]|$)' /etc/hosts || fail "required /etc/hosts mapping is missing"

echo "PASS: exercise 17 outcomes verified"
