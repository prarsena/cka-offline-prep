#!/bin/bash
set -e

# Step 1: Create namespace
kubectl create namespace relative

# Step 2: Create deployment
kubectl -n relative create deployment nodeport-deployment \
  --image=nginx:1.27.2 --replicas=2

# Step 3: Expose deployment via NodePort
echo "Deployment 'nodeport-deployment' created in namespace 'relative'."
echo "Task: expose it via NodePort using a Service."