#!/usr/bin/env bash
set -euo pipefail
CKA_PROJECT_ROOT="${CKA_PROJECT_ROOT:-$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)}"
fail() { echo "FAIL: $*" >&2; exit 1; }
echo "Validating exercise 03"
kubectl get deployment wordpress -n default -o json | python3 -c 'import json,sys; d=json.load(sys.stdin); cs=d["spec"]["template"]["spec"]["containers"]; names={c["name"] for c in cs}; assert "sidecar" in names, "sidecar container is missing"; main=next(c for c in cs if c["name"]=="wordpress"); side=next(c for c in cs if c["name"]=="sidecar"); assert side.get("image")=="busybox:stable", "wrong sidecar image"; assert "tail -F /var/log/wordpress.log" in " ".join(side.get("command",[])+side.get("args",[])), "sidecar must run tail -F on the shared log"; mounts=lambda c:{m["name"] for m in c.get("volumeMounts",[]) if m.get("mountPath")=="/var/log"}; assert mounts(main)&mounts(side), "containers do not share the /var/log volume"'
[[ "$(kubectl get deployment wordpress -n default -o jsonpath='{.status.availableReplicas}')" == 1 ]] || fail "WordPress pod with the sidecar is not available"

echo "PASS: exercise 03 outcomes verified"
