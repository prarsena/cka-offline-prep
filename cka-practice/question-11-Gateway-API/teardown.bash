#!/usr/bin/env bash
set -euo pipefail
kubectl delete httproute web-route --ignore-not-found
kubectl delete gateway web-gateway --ignore-not-found
kubectl delete gatewayclass nginx-class --ignore-not-found
kubectl delete ingress web --ignore-not-found
kubectl delete secret web-tls --ignore-not-found
kubectl delete service web-service --ignore-not-found
kubectl delete deployment web-deployment --ignore-not-found
if [[ ! -f "$CKA_STATE_DIR/question-11/gateway-crds-preexisting" ]]; then
  kubectl delete -f "$CKA_PROJECT_ROOT/offline-cache/manifests/gateway-api-v1.1.0.yaml" --ignore-not-found
  for crd in gatewayclasses.gateway.networking.k8s.io gateways.gateway.networking.k8s.io grpcroutes.gateway.networking.k8s.io httproutes.gateway.networking.k8s.io referencegrants.gateway.networking.k8s.io; do
    existing="$(kubectl get "crd/$crd" --ignore-not-found -o name)"
    [[ -z "$existing" ]] || kubectl wait --for=delete "crd/$crd" --timeout=60s
  done
fi
