#!/usr/bin/env bash
set -euo pipefail
kubectl delete namespace priority --ignore-not-found
kubectl delete priorityclass high-priority --ignore-not-found
kubectl delete priorityclass user-critical --ignore-not-found
