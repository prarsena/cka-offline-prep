#!/usr/bin/env bash
set -euo pipefail
kubectl delete storageclass local-storage --ignore-not-found
STATE="$CKA_STATE_DIR/question-14/default-classes.before"
if [[ -f "$STATE" ]]; then
  while IFS=$'\t' read -r class had_annotation previous_value; do
    [[ -n "$class" ]] || continue
    if [[ "$had_annotation" == 1 ]]; then
      kubectl annotate storageclass "$class" "storageclass.kubernetes.io/is-default-class=${previous_value}" --overwrite
    else
      current="$(kubectl get storageclass "$class" -o jsonpath='{.metadata.annotations.storageclass\.kubernetes\.io/is-default-class}')"
      if [[ -n "$current" ]]; then kubectl annotate storageclass "$class" storageclass.kubernetes.io/is-default-class-; fi
    fi
  done < "$STATE"
fi
