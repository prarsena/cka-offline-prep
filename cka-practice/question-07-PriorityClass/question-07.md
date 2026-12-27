# PriorityClass
An existing Deployment named `busybox-logger` runs in the `priority` namespace.
The cluster already has at least one user-defined PriorityClass.

## Tasks
1. Create a user-workload PriorityClass named `high-priority`. Its value must be
   exactly one less than the highest existing user-defined PriorityClass.
2. Patch `busybox-logger` in the `priority` namespace to use `high-priority`.

Video: [Watch](https://youtu.be/CZzxGyF6OHc)
## Documentation reference
Tip: Navigate the documentation manually to build familiarity with its structure
(yaml) Reference -> Command line tool (kubectl) -> kubectl reference -> kubectle create -> kubectl create priorityClass
https://kubernetes.io/docs/reference/kubectl/generated/kubectl_create/kubectl_create_priorityclass/
(patch by A-Elfiiky) Tasks -> Manage Kubernetes Objects -> Update API Objects in place using Kubectl patch
https://kubernetes.io/docs/tasks/manage-kubernetes-objects/update-api-object-kubectl-patch/
