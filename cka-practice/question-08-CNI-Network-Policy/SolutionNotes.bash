# Use the versioned Calico manifests cached by scripts/prepare-offline.sh.
kubectl apply -f ./offline-cache/manifests/calico/tigera-operator-v3.28.2.yaml

# The custom resource is configured for the cluster's 10.244.0.0/16 pod CIDR.
kubectl apply -f ./offline-cache/manifests/calico/custom-resources-v3.28.2.yaml

kubectl get tigerastatus
kubectl get pods -n calico-system
kubectl get pods -A
