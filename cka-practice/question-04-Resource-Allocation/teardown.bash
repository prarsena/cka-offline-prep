#!/usr/bin/env bash
set -euo pipefail
kubectl delete deployment wordpress -n default --ignore-not-found
