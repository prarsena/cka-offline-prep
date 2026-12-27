#!/usr/bin/env bash
set -euo pipefail
kubectl delete namespace argocd --ignore-not-found
# Keep offline-cache/answers/argo-helm.yaml: it is the user's requested output.
