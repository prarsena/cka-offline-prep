#!/bin/bash
set -e

# The runner saved the exact original manifest in the ignored project state directory.
# Simulate migration issue - change etcd client port to peer port 2380.
limactl shell cka-cp sudo sed -i 's/:2379/:2380/g' /etc/kubernetes/manifests/kube-apiserver.yaml

# Step 3: Show kube-apiserver pod status/logs
echo "Checking kube-apiserver container..."
limactl shell cka-cp sudo sh -c 'id=$(crictl ps -a | grep kube-apiserver | awk "{print \$1}" | head -n 1); if [ -n "$id" ]; then crictl logs "$id" | tail -n 10 || true; else echo "kube-apiserver pod not found yet"; fi'

# Step 4: Verify that kubectl fails as API server is down
kubectl get nodes || echo "As expected, API server is down due to misconfigured etcd client port."
