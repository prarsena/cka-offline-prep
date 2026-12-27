# Remove TLSv1.2 from the ConfigMap's ssl_protocols setting.
kubectl edit configmap nginx-config -n nginx-static
kubectl rollout restart deployment/nginx-static -n nginx-static

# Add the local hostname on macOS.
echo '127.0.0.1 ckaquestion.k8s.local' | sudo tee -a /etc/hosts

# In a separate terminal, keep this port-forward running:
kubectl port-forward -n nginx-static svc/nginx-static 18443:443

# Test TLS from another terminal:
curl -vk --tls-max 1.2 https://ckaquestion.k8s.local:18443
curl -vk --tlsv1.3 https://ckaquestion.k8s.local:18443
