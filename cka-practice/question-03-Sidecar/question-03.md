# Sidecar Container

## Task
Update the existing `wordpress` Deployment by adding a sidecar container named
`sidecar` using the `busybox:stable` image.
The new sidecar container must share the log volume and run
`/bin/sh -c 'tail -F /var/log/wordpress.log'`. Use `tail -F` (capital F) so
the sidecar follows the log if the file is rotated or recreated.

Video: [Watch](https://youtu.be/3xraEGGQJDY)
## Documentation reference
Tip: Navigate the documentation manually to build familiarity with its structure
Concepts -> Workloads -> pod -> Sidecar Containers
https://kubernetes.io/docs/concepts/workloads/pods/sidecar-containers/
