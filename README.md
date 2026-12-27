# Kubernetes Training Lab

Scripts and a manifest for creating a local Kubernetes cluster with Lima and
practicing cluster troubleshooting.

## Requirements

- macOS on Apple Silicon (the base VM image is ARM64)
- [Lima](https://lima-vm.io/) and its `limactl` command
- `kubectl`

## Quick start

Run these commands from this project directory:

```sh
./build-base.sh
./spin-up-cluster.sh
export KUBECONFIG="$HOME/.kube/cka-config"
kubectl get nodes -o wide
```

`build-base.sh` creates the `cka-base` Lima VM with Kubernetes tools and
containerd installed. **It deletes any existing `cka-base` VM before rebuilding
it.**

`spin-up-cluster.sh` clones that base into a control-plane VM (`cka-cp`) and
two worker VMs (`cka-w1`, `cka-w2`), initializes Kubernetes, installs Flannel
on a fresh cluster (or preserves Calico after exercise 8), and writes the host
kubeconfig to `~/.kube/cka-config`.

## Practice and workload

For the 19 CKA-PREP exercises and the offline preparation workflow, see
[`basic-readme.md`](basic-readme.md).

- `break-cluster.sh` randomly injects one of four Kubernetes faults into the
  running cluster and prints a troubleshooting ticket. Diagnose it with
  `kubectl`; if you get stuck, the script prints how to reveal the answer from
  `/tmp/.cka-answer-key`. Run the spin-up script first.
- `webserver.yaml` defines a Deployment running three replicas of
  `nginx:1.27.2`. Apply it with:

  ```sh
  kubectl apply -f webserver.yaml
  kubectl get deployments,pods
  ```

To stop the VMs when finished:

```sh
limactl stop cka-cp cka-w1 cka-w2
```
