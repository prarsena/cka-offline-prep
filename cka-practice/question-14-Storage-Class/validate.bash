#!/usr/bin/env bash
set -euo pipefail
CKA_PROJECT_ROOT="${CKA_PROJECT_ROOT:-$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)}"
fail() { echo "FAIL: $*" >&2; exit 1; }
echo "Validating exercise 14"
kubectl get storageclass local-storage -o json | python3 -c 'import json,sys; s=json.load(sys.stdin); assert s["provisioner"]=="rancher.io/local-path", "wrong provisioner"; assert s["volumeBindingMode"]=="WaitForFirstConsumer", "wrong volumeBindingMode"; assert s.get("metadata",{}).get("annotations",{}).get("storageclass.kubernetes.io/is-default-class")=="true", "local-storage is not default"'
defaults="$(kubectl get storageclass -o jsonpath='{range .items[?(@.metadata.annotations.storageclass\.kubernetes\.io/is-default-class=="true")]}{.metadata.name}{"\n"}{end}')"
[[ "$defaults" == local-storage ]] || fail "local-storage must be the only default StorageClass; defaults: ${defaults:-none}"

echo "PASS: exercise 14 outcomes verified"
