#!/usr/bin/env bash
set -euo pipefail
kubectl delete deployment wordpress -n default --ignore-not-found
kubectl delete service wordpress -n default --ignore-not-found
