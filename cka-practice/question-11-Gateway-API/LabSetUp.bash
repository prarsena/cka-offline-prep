#!/bin/bash
set -e

echo "Setting up Kubernetes Gateway API migration lab..."

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
TLS_DIR="${CKA_STATE_DIR:?run this setup through run-question.sh}/question-11"
mkdir -p "$TLS_DIR"

# Install the staged Gateway API CRDs without fetching the upstream Kustomize source.
if [[ -f "${CKA_STATE_DIR:?run setup via run-question.sh}/question-11/gateway-crds-preexisting" ]]; then
  echo "Using the complete pre-existing Gateway API CRD installation."
else
  echo "Installing cached Gateway API CRDs..."
  kubectl apply -f "${PROJECT_ROOT}/offline-cache/manifests/gateway-api-v1.1.0.yaml" >/dev/null
  for crd in gatewayclasses.gateway.networking.k8s.io gateways.gateway.networking.k8s.io grpcroutes.gateway.networking.k8s.io httproutes.gateway.networking.k8s.io referencegrants.gateway.networking.k8s.io; do
    kubectl wait --for=condition=Established "crd/$crd" --timeout=60s
  done
fi

# 2. Deploy a simple nginx web app
cat <<EOF | kubectl apply -f -
apiVersion: apps/v1
kind: Deployment
metadata:
  name: web-deployment
spec:
  replicas: 2
  selector:
    matchLabels:
      app: web
  template:
    metadata:
      labels:
        app: web
    spec:
      containers:
      - name: web
        image: nginx:1.27.2
        imagePullPolicy: IfNotPresent
        ports:
        - containerPort: 80
EOF

# 3. Create a service for the web app
cat <<EOF | kubectl apply -f -
apiVersion: v1
kind: Service
metadata:
  name: web-service
spec:
  selector:
    app: web
  ports:
  - name: http
    port: 80
    targetPort: 80
EOF

# 4. Create a self-signed TLS certificate and secret
echo "Creating TLS certificate..."
openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
  -keyout "${TLS_DIR}/tls.key" -out "${TLS_DIR}/tls.crt" \
  -subj "/CN=gateway.web.k8s.local/O=web" >/dev/null 2>&1

kubectl create secret tls web-tls --cert="${TLS_DIR}/tls.crt" --key="${TLS_DIR}/tls.key" >/dev/null
rm -f "${TLS_DIR}/tls.crt" "${TLS_DIR}/tls.key"

# 5. Create an existing Ingress resource (to migrate from)
cat <<EOF | kubectl apply -f -
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: web
  annotations:
    nginx.ingress.kubernetes.io/rewrite-target: /
spec:
  tls:
  - hosts:
    - gateway.web.k8s.local
    secretName: web-tls
  rules:
  - host: gateway.web.k8s.local
    http:
      paths:
      - path: /
        pathType: Prefix
        backend:
          service:
            name: web-service
            port:
              number: 80
EOF

# 6. Create a working GatewayClass (using a mock nginx controller)
cat <<EOF | kubectl apply -f -
apiVersion: gateway.networking.k8s.io/v1
kind: GatewayClass
metadata:
  name: nginx-class
spec:
  controllerName: example.net/nginx-gateway-controller
EOF

echo
echo "[OK] Gateway API lab setup complete!"
echo
echo "Resources created:"
echo "  - Deployment: web-deployment"
echo "  - Service: web-service"
echo "  - Ingress: web"
echo "  - GatewayClass: nginx-class"
echo
echo "Next steps:"
echo "  1.  Create a Gateway named web-gateway using hostname gateway.web.k8s.local and nginx-class."
echo "  2.  Create a HTTPRoute named web-route referencing web-service."
echo "  3.  Use 'kubectl get gatewayclass,gateway,httproute -A' to verify."
