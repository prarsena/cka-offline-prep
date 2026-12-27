# Taints & Tolerations

## Tasks
In this local cluster, use worker `cka-w1`.
1. Add the taint `PERMISSION=granted:NoSchedule` so ordinary pods are not scheduled on that node.
2. Schedule a Pod on `cka-w1` by adding the matching toleration.

Video: [Watch](https://youtu.be/oy6Mdqt1-jk)
## Documentation reference
Tip: Navigate the documentation manually to build familiarity with its structure
Concepts -> Scheduling, Preemption and Eviction -> Taints and Tolerations
https://kubernetes.io/docs/concepts/scheduling-eviction/taint-and-toleration/
