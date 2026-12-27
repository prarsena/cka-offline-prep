# Offline CKA Practice

The project contains a local Lima Kubernetes cluster and 19 exercises under
`cka-practice/`. Run the commands below from the project root.

## Requirements and connected preparation

Use macOS on Apple Silicon with Homebrew:

```bash
brew install lima kubectl glow python
```

The first preparation is connected: build the reusable `cka-base` VM, start the
cluster, and cache the exercise manifests, charts, binaries, and container
images. `build-base.sh` deletes and rebuilds `cka-base`; do not rerun it to
reset an exercise.

```bash
./build-base.sh
./spin-up-cluster.sh
export KUBECONFIG="$HOME/.kube/cka-config"
kubectl get nodes -o wide
./scripts/prepare-offline.sh
```

Wait for `cka-cp`, `cka-w1`, and `cka-w2` to be `Ready`. Keep the Lima VMs and
`offline-cache/`; exercise setup, validation, and teardown use those cached
assets and do not download packages. The first VM build, Kubernetes bootstrap,
and preparation still need internet access.

## Run, validate, and teardown

Set `KUBECONFIG` as above and run from the project root. Supply a number or a
directory name:

```bash
./cka-practice/scripts/run-question.sh 5
./cka-practice/scripts/run-question.sh question-05-HPA
./cka-practice/scripts/validate-question.sh 5
./cka-practice/scripts/teardown-question.sh 5
```

Setup creates the exercise scenario and displays its Markdown prompt. **Setup
does not teardown automatically**; the lab remains available while you solve
it. Validate your changes before teardown. Teardown is idempotent and removes
only resources the exercise owns, restores captured host/node settings where
applicable, and leaves exercise outputs (such as generated manifests) intact.
Setup is additive challenge provisioning; teardown is ownership-scoped cleanup,
not a generic cluster cleanup. Exercise 8 is the explicit full-cluster-reset
exception.
`cleanup-question.sh` and each folder's `cleanup.bash` remain compatibility
aliases for teardown.

Only one exercise may be active at a time. An ignored project-local
`.cka-state/active-question` marker records it; this also prevents the shared
default-namespace workloads in exercises 3 and 4 from overlapping. Setup
preflights refuse resource-name collisions instead of adopting or deleting
pre-existing resources. If setup fails, its marker is retained so you can run
teardown and recover. Teardown removes the marker only after success.

If a marker is stale, first run teardown for the marked exercise. If that
cannot work because its cluster/VM is unavailable, inspect the named resources
and saved files in `.cka-state/`, recover or remove only that exercise's
resources, and remove `.cka-state/active-question` only after confirming the
exercise is fully gone. Do not clear the marker merely to start another lab.

Validation supports every exercise number from 1 through 19. `all` invokes all
19 validators and returns nonzero if any check fails or a validator is
unavailable; it checks current cluster state, it does not set up all exercises.

```bash
./cka-practice/scripts/validate-question.sh all
```

## Special exercises

- **Exercise 8 (Calico):** its teardown performs a full reset of Kubernetes
  workloads and cluster state on the existing three Lima VMs, then bootstraps
  the initial Flannel baseline from local manifests and cached images. It does
  not delete the VMs, `cka-base`, or cached images, and does not download
  anything. This reset intentionally discards all cluster workloads/state.
  The root reset command checks cached prerequisites first:
  `./reset-cluster.sh --check`; run `./reset-cluster.sh --yes` only when you
  intend to discard all cluster state.
- **Exercise 9 (cri-dockerd):** perform its task on `cka-cp` with
  `limactl shell cka-cp`. Teardown disables/removes only the lab-installed
  files and service, then restores the four sysctl values captured before
  setup.
- **Exercise 10:** the local cluster's target worker is `cka-w1` (the upstream
  prompt's `node01` is not present here).
- **Exercise 15 (Etcd Fix):** setup saves the exact original
  `/etc/kubernetes/manifests/kube-apiserver.yaml` on the host before breaking
  it. Teardown streams that saved file back into `cka-cp`, so it works while
  the API is down, and waits for API recovery before clearing the active marker.
- **Exercise 17:** the prompt asks you to add `127.0.0.1
  ckaquestion.k8s.local` to the macOS `/etc/hosts`; teardown removes only that
  exact entry.

## Exercise index

| # | Exercise |
|---:|---|
| 01 | MariaDB — Persistent Volume |
| 02 | Argo CD — Helm chart without CRDs |
| 03 | Sidecar Container |
| 04 | Resource Allocation |
| 05 | HPA — HorizontalPodAutoscaler |
| 06 | CRDs — cert-manager |
| 07 | PriorityClass |
| 08 | CNI & Network Policy |
| 09 | cri-dockerd |
| 10 | Taints & Tolerations |
| 11 | Gateway API |
| 12 | Ingress |
| 13 | Network Policy |
| 14 | Storage Class |
| 15 | Etcd Fix |
| 16 | NodePort Service |
| 17 | TLS Config |
| 18 | kubectl patch — Resource Limits |
| 19 | Resource Allocation v2 — Pod Scheduling |

Stop the cluster but keep its VMs for offline use:

```bash
limactl stop cka-cp cka-w1 cka-w2
```

Restart with `./spin-up-cluster.sh`.
