# Storage Class

## Tasks
1. Create a StorageClass named `local-storage` with provisioner
   `rancher.io/local-path` and `volumeBindingMode: WaitForFirstConsumer`. Do not
   make it the default yet.
2. Patch `local-storage` to make it the default StorageClass.
3. Ensure `local-storage` is the only default StorageClass.

Do not modify any existing Deployments or PersistentVolumeClaims.

Video: [Watch](https://youtu.be/di7X7OHn2fc)
