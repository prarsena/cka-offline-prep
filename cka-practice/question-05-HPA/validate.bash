#!/usr/bin/env bash
set -euo pipefail
CKA_PROJECT_ROOT="${CKA_PROJECT_ROOT:-$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)}"
fail() { echo "FAIL: $*" >&2; exit 1; }
echo "Validating exercise 05"
kubectl get hpa apache-server -n autoscale -o json | python3 -c 'import json,sys; h=json.load(sys.stdin); s=h["spec"]; assert s["scaleTargetRef"]["kind"]=="Deployment" and s["scaleTargetRef"]["name"]=="apache-deployment", "wrong HPA target"; assert s["minReplicas"]==1 and s["maxReplicas"]==4, "expected 1..4 replicas"; assert any(m.get("resource",{}).get("name")=="cpu" and m.get("resource",{}).get("target",{}).get("averageUtilization")==50 for m in s.get("metrics",[])), "CPU target is not 50%"; assert s.get("behavior",{}).get("scaleDown",{}).get("stabilizationWindowSeconds")==30, "downscale stabilization window must be 30 seconds"'

echo "PASS: exercise 05 outcomes verified"
