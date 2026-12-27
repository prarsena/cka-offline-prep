# MariaDB — Persistent Volume
An existing MariaDB Deployment in the `mariadb` namespace was accidentally
deleted. Re-establish it while preserving its data by reusing the available
PersistentVolume.

## Task
A PersistentVolume already exists and is retained for reuse. It is the only
PersistentVolume in the cluster.

1. Create a PersistentVolumeClaim (PVC) named `mariadb` in the `mariadb`
   namespace with access mode `ReadWriteOnce` and storage request `250Mi`.
2. Edit `./mariadb-deploy.yaml` to use the PVC you created.
3. Apply the updated Deployment manifest.
4. Ensure the MariaDB Deployment is running and stable.

Video: [Watch](https://youtu.be/aXvvc1EB1zg)

## Documentation reference
Tip: Navigate the documentation manually to build familiarity with its
structure: Concepts → Storage → Persistent Volumes.

[Persistent Volumes documentation](https://kubernetes.io/docs/concepts/storage/persistent-volumes/)
