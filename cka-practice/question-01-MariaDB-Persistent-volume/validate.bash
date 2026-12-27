#!/usr/bin/env bash
set -euo pipefail
CKA_PROJECT_ROOT="${CKA_PROJECT_ROOT:-$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)}"
fail() { echo "FAIL: $*" >&2; exit 1; }
echo "Validating exercise 01"
kubectl get namespace mariadb >/dev/null
[[ "$(kubectl get pvc mariadb -n mariadb -o jsonpath='{.status.phase}')" == Bound ]] || fail "mariadb PVC is not Bound"
[[ "$(kubectl get pvc mariadb -n mariadb -o jsonpath='{.spec.volumeName}')" == mariadb-pv ]] || fail "PVC is not reusing mariadb-pv"
[[ "$(kubectl get pvc mariadb -n mariadb -o jsonpath='{.spec.accessModes[0]}')" == ReadWriteOnce ]] || fail "PVC access mode must be ReadWriteOnce"
[[ "$(kubectl get pvc mariadb -n mariadb -o jsonpath='{.spec.resources.requests.storage}')" == 250Mi ]] || fail "PVC request must be 250Mi"
[[ "$(kubectl get deployment mariadb -n mariadb -o jsonpath='{.status.availableReplicas}')" == 1 ]] || fail "MariaDB deployment is not available"
[[ "$(kubectl get deployment mariadb -n mariadb -o jsonpath='{.spec.template.spec.volumes[?(@.name=="mariadb-storage")].persistentVolumeClaim.claimName}')" == mariadb ]] || fail "Deployment does not reference PVC mariadb"

echo "PASS: exercise 01 outcomes verified"
