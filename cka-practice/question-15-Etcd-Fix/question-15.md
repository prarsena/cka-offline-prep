# Etcd Fix
After a cluster migration, the control-plane kube-apiserver is not coming up.
Before migration, etcd was external and highly available. The migrated API
server is now pointed at the etcd peer port `2380`.

## Task
Fix the issue. Setup changes the static Pod manifest on the local `cka-cp` Lima
VM. Run repair commands inside that VM with:

```bash
limactl shell cka-cp
```

Video: [Watch](https://youtu.be/IL448T6r8H4)
