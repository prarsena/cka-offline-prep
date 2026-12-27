#!/usr/bin/env bash
set -euo pipefail
CKA_PROJECT_ROOT="${CKA_PROJECT_ROOT:-$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)}"
fail() { echo "FAIL: $*" >&2; exit 1; }
echo "Validating exercise 06"
for f in resources.yaml subject.yaml; do [[ -s "$CKA_PROJECT_ROOT/offline-cache/answers/$f" ]] || fail "missing generated output $CKA_PROJECT_ROOT/offline-cache/answers/$f"; done
[[ "$(grep -c 'cert-manager.io' "$CKA_PROJECT_ROOT/offline-cache/answers/resources.yaml")" -ge 6 ]] || fail "resources.yaml does not list the cert-manager CRDs"
grep -qi 'subject' "$CKA_PROJECT_ROOT/offline-cache/answers/subject.yaml" || fail "subject.yaml does not contain the Certificate subject documentation"

echo "PASS: exercise 06 outcomes verified"
