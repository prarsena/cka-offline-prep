#!/usr/bin/env bash
set -euo pipefail
kubectl delete namespace cert-manager --ignore-not-found
kubectl delete -f "$CKA_PROJECT_ROOT/offline-cache/manifests/cert-manager-crds-v1.14.0.yaml" --ignore-not-found
for crd in certificaterequests.cert-manager.io certificates.cert-manager.io challenges.acme.cert-manager.io clusterissuers.cert-manager.io issuers.cert-manager.io orders.acme.cert-manager.io; do
  existing="$(kubectl get "crd/$crd" --ignore-not-found -o name)"
  [[ -z "$existing" ]] || kubectl wait --for=delete "crd/$crd" --timeout=60s
done
# Keep resources.yaml and subject.yaml as user-created exercise outputs.
