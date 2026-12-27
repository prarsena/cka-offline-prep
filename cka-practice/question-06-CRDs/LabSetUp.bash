#!/bin/bash
set -e

echo "Creating namespace: cert-manager"
kubectl create ns cert-manager --dry-run=client -o yaml | kubectl apply -f -

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
echo "Applying cert-manager CRDs..."
kubectl apply -f "${PROJECT_ROOT}/offline-cache/manifests/cert-manager-crds-v1.14.0.yaml"
for crd in certificaterequests.cert-manager.io certificates.cert-manager.io challenges.acme.cert-manager.io clusterissuers.cert-manager.io issuers.cert-manager.io orders.acme.cert-manager.io; do
  kubectl wait --for=condition=Established "crd/$crd" --timeout=60s
done

echo "Creating minimal cert-manager Deployment..."
cat <<EOF | kubectl apply -n cert-manager -f -
apiVersion: apps/v1
kind: Deployment
metadata:
  name: cert-manager
spec:
  replicas: 1
  selector:
    matchLabels:
      app: cert-manager
  template:
    metadata:
      labels:
        app: cert-manager
    spec:
      containers:
      - name: cert-manager
        image: quay.io/jetstack/cert-manager-controller:v1.14.0
        args: ["--v=2"]
EOF

echo "[OK] Cert-Manager setup complete."
