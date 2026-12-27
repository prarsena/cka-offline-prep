#!/usr/bin/env bash
set -euo pipefail
kubectl delete deployment mariadb -n mariadb --ignore-not-found
kubectl delete pvc mariadb -n mariadb --ignore-not-found
kubectl delete pv mariadb-pv --ignore-not-found
kubectl delete namespace mariadb --ignore-not-found
rm -f "$CKA_PROJECT_ROOT/mariadb-deploy.yaml"
