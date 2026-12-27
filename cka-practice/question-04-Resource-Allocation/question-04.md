# Resource Allocation
You are managing a WordPress application in a Kubernetes cluster. Adjust its
Pod resource requests and limits to ensure stable operation.

## Tasks
1. Scale the `wordpress` Deployment to 0 replicas.
2. Divide node resources fairly and equally across all 3 Pods, leaving sufficient
   overhead to avoid node instability.
3. Use exactly the same resource requests and limits for init and main
   containers.
4. Scale the Deployment back to 3 replicas.

Video: [Watch](https://youtu.be/ZqGDdETii8c)
## Documentation reference
Tip: Navigate the documentation manually to build familiarity with its structure
Concepts -> Configuration -> Resource Management for Pods and Containers
https://kubernetes.io/docs/concepts/configuration/manage-resources-containers/
