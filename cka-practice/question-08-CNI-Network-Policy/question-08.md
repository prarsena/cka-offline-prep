# CNI & Network Policy
Install and configure Calico v3.28.2 from these cached manifests:

- `./offline-cache/manifests/calico/tigera-operator-v3.28.2.yaml`
- `./offline-cache/manifests/calico/custom-resources-v3.28.2.yaml`

The resulting CNI must meet these requirements:
1. Let pods communicate with each other
2. Support NetworkPolicy enforcement
3. Be installed from manifests

Setup removes the cluster's existing Flannel CNI. The cached Calico custom
resource uses this cluster's Pod CIDR, `10.244.0.0/16`.

**Teardown resets all Kubernetes workloads and cluster state on the three Lima
nodes, then restores the Flannel baseline.**

Video: [Watch](https://youtu.be/Uc04Ui4x3EM)
