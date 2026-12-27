#!/usr/bin/env bash
set -euo pipefail
kubectl delete namespace patch-ns --ignore-not-found
