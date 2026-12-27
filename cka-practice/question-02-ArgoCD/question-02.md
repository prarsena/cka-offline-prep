# Argo CD

## Task
Install Argo CD in a Kubernetes cluster using Helm without installing its
preinstalled CRDs.
1. Create a namespace called argocd
2. Install and template the cached chart at
   `./offline-cache/helm/argocd/argo-cd-7.7.3.tgz`
3. Ensure that CRDs are not installed by configuring the chart accordingly
4. Save the generated YAML manifest to ./offline-cache/answers/argo-helm.yaml

Note: The `--skip-crds` Helm flag does not reliably prevent CRD installation for
all charts. Some charts, including Argo CD, bundle CRDs as regular templates
controlled by a chart value. Look for the chart's `crds` value and set it to
`false`.

Video: [Watch](https://youtu.be/e0YGRSjb8CU)
