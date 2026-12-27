#!/usr/bin/env bash
set -euo pipefail
kubectl delete namespace autoscale --ignore-not-found
kubectl delete -f "$CKA_PROJECT_ROOT/offline-cache/manifests/metrics-server-v0.7.2.yaml" --ignore-not-found
