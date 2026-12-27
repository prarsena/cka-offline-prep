#!/usr/bin/env bash
set -euo pipefail

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
STATE_DIR="${CKA_STATE_DIR:-$PROJECT_ROOT/.cka-state}"
ID="${1:?exercise directory required}"
exists() {
  local result
  if [[ -n "${3:-}" ]]; then
    result="$(kubectl get "$1" "$2" -n "$3" --ignore-not-found -o name)" || {
      echo "Preflight could not query $1/$2." >&2
      return 2
    }
  else
    result="$(kubectl get "$1" "$2" --ignore-not-found -o name)" || {
      echo "Preflight could not query $1/$2." >&2
      return 2
    }
  fi
  [[ -n "$result" ]]
}
refuse_if_exists() {
  if exists "$@"; then
    echo "Preflight refused: pre-existing resource $* would be changed or removed." >&2
    exit 1
  else
    local rc=$?
    [[ $rc -eq 1 ]] || exit "$rc"
  fi
}

case "$ID" in
  question-01-*)
    refuse_if_exists ns mariadb
    refuse_if_exists pv mariadb-pv
    [[ ! -e "$PROJECT_ROOT/mariadb-deploy.yaml" ]] || { echo "Preflight refused: $PROJECT_ROOT/mariadb-deploy.yaml already exists." >&2; exit 1; }
    ;;
  question-02-*) refuse_if_exists ns argocd ;;
  question-03-*) refuse_if_exists deployment wordpress default; refuse_if_exists service wordpress default ;;
  question-04-*) refuse_if_exists deployment wordpress default; refuse_if_exists service wordpress default ;;
  question-05-*)
    refuse_if_exists ns autoscale
    metrics_manifest="$PROJECT_ROOT/offline-cache/manifests/metrics-server-v0.7.2.yaml"
    [[ -s "$metrics_manifest" ]] || { echo "Missing cached metrics-server manifest: $metrics_manifest" >&2; exit 1; }
    while IFS= read -r resource; do
      [[ -n "$resource" ]] || continue
      existing="$(kubectl get "$resource" -n kube-system --ignore-not-found -o name)"
      [[ -z "$existing" ]] || { echo "Preflight refused: metrics-server resource already exists: $existing" >&2; exit 1; }
    done < <(kubectl create --dry-run=client -f "$metrics_manifest" -o name)
    ;;
  question-06-*)
    refuse_if_exists ns cert-manager
    for crd in certificaterequests.cert-manager.io certificates.cert-manager.io challenges.acme.cert-manager.io clusterissuers.cert-manager.io issuers.cert-manager.io orders.acme.cert-manager.io; do
      refuse_if_exists crd "$crd"
    done
    ;;
  question-07-*)
    refuse_if_exists ns priority
    refuse_if_exists priorityclass high-priority
    refuse_if_exists priorityclass user-critical
    other_user_classes="$(kubectl get priorityclass -o json | python3 -c 'import json,sys; items=json.load(sys.stdin)["items"]; print(" ".join(x["metadata"]["name"] for x in items if x["metadata"]["name"] not in ("system-cluster-critical","system-node-critical")))')"
    [[ -z "$other_user_classes" ]] || { echo "Preflight refused: existing user PriorityClasses would change the exercise's expected highest value: $other_user_classes" >&2; exit 1; }
    ;;
  question-08-*)
    if exists ns kube-flannel; then
      :
    else
      rc=$?
      [[ $rc -eq 1 ]] && { echo "Preflight refused: Flannel baseline is absent; Q8 requires the Flannel cluster." >&2; exit 1; }
      exit "$rc"
    fi
    if exists ns tigera-operator; then
      echo "Preflight refused: Calico is already installed." >&2; exit 1
    else
      rc=$?
      [[ $rc -eq 1 ]] || exit "$rc"
    fi
    if exists ns calico-system; then
      echo "Preflight refused: Calico is already installed." >&2; exit 1
    else
      rc=$?
      [[ $rc -eq 1 ]] || exit "$rc"
    fi
    for node in cka-cp cka-w1 cka-w2; do
      limactl shell "$node" sudo test -s /etc/cni/net.d/10-flannel.conflist || {
        echo "Preflight refused: expected Flannel CNI config is missing on $node." >&2; exit 1
      }
      if limactl shell "$node" sudo test -e /etc/cni/net.d/10-calico.conflist; then
        echo "Preflight refused: Calico CNI config exists on $node." >&2; exit 1
      fi
    done
    ;;
  question-09-*)
    node_home="$(limactl shell cka-cp sh -c 'printf %s "$HOME"')"
    limactl shell cka-cp sudo bash -c '
      test ! -e /usr/bin/cri-dockerd &&
      test ! -e /etc/systemd/system/cri-docker.service &&
      test ! -e /etc/systemd/system/cri-docker.socket &&
      test ! -e /etc/sysctl.d/kube.conf &&
      ! systemctl cat cri-docker.service >/dev/null 2>&1 &&
      ! systemctl cat cri-docker.socket >/dev/null 2>&1 &&
      ! systemctl is-active --quiet cri-docker.service &&
      ! systemctl is-active --quiet cri-docker.socket &&
      ! systemctl is-enabled --quiet cri-docker.service &&
      ! systemctl is-enabled --quiet cri-docker.socket
    ' || { echo "Preflight refused: cri-dockerd files or service already exist on cka-cp." >&2; exit 1; }
    limactl shell cka-cp test ! -e "${node_home}/cka-q9" || { echo "Preflight refused: existing staging directory ${node_home}/cka-q9." >&2; exit 1; }
    mkdir -p "$STATE_DIR/question-09"
    limactl shell cka-cp sudo bash -c '
      for key in net.bridge.bridge-nf-call-iptables net.ipv6.conf.all.forwarding net.ipv4.ip_forward net.netfilter.nf_conntrack_max; do
        printf "%s=%s\n" "$key" "$(sysctl -n "$key")"
      done
    ' > "$STATE_DIR/question-09/sysctls.before"
    touch "$STATE_DIR/question-09/preflight-ok"
    ;;
  question-10-*)
    kubectl get node cka-w1 >/dev/null
    if kubectl get node cka-w1 -o jsonpath='{.spec.taints[*].key}' | tr ' ' '\n' | grep -qx PERMISSION; then
      echo "Preflight refused: cka-w1 already has a PERMISSION taint." >&2; exit 1
    fi
    refuse_if_exists pod nginx default; refuse_if_exists pod nginx-fail default
    ;;
  question-11-*)
    gateway_crds=(gatewayclasses.gateway.networking.k8s.io gateways.gateway.networking.k8s.io grpcroutes.gateway.networking.k8s.io httproutes.gateway.networking.k8s.io referencegrants.gateway.networking.k8s.io)
    found_gateway_crds=0
    for crd in "${gateway_crds[@]}"; do
      if exists crd "$crd"; then
        found_gateway_crds=$((found_gateway_crds + 1))
      else
        rc=$?
        [[ $rc -eq 1 ]] || exit "$rc"
      fi
    done
    if [[ "$found_gateway_crds" -ne 0 && "$found_gateway_crds" -ne "${#gateway_crds[@]}" ]]; then
      echo "Preflight refused: only some Gateway API CRDs exist; setup will not change a partial pre-existing installation." >&2
      exit 1
    fi
    for resource in deployment/web-deployment service/web-service secret/web-tls ingress/web gatewayclass/nginx-class; do
      kind="${resource%%/*}"; name="${resource#*/}"
      refuse_if_exists "$kind" "$name"
    done
    mkdir -p "$STATE_DIR/question-11"
    if [[ "$found_gateway_crds" -eq "${#gateway_crds[@]}" ]]; then touch "$STATE_DIR/question-11/gateway-crds-preexisting"; fi
    ;;
  question-12-*) refuse_if_exists ns echo-sound ;;
  question-13-*)
    refuse_if_exists ns frontend; refuse_if_exists ns backend
    for f in network-policy-1.yaml network-policy-2.yaml network-policy-3.yaml; do
      [[ ! -e "$PROJECT_ROOT/network-policies/$f" ]] || { echo "Preflight refused: $PROJECT_ROOT/network-policies/$f already exists." >&2; exit 1; }
    done
    ;;
  question-14-*)
    refuse_if_exists storageclass local-storage
    mkdir -p "$STATE_DIR/question-14"
    kubectl get storageclass -o json | python3 -c 'import json,sys; key="storageclass.kubernetes.io/is-default-class"; items=json.load(sys.stdin)["items"]; [print(x["metadata"]["name"]+"\t"+("1" if key in x.get("metadata",{}).get("annotations",{}) else "0")+"\t"+x.get("metadata",{}).get("annotations",{}).get(key,"")) for x in items]' > "$STATE_DIR/question-14/default-classes.before"
    ;;
  question-15-*)
    [[ -d "$STATE_DIR" ]] || mkdir -p "$STATE_DIR"
    [[ ! -e "$STATE_DIR/question-15-apiserver.yaml" ]] || { echo "A Q15 manifest backup already exists; inspect stale state before retrying." >&2; exit 1; }
    mkdir -p "$STATE_DIR/question-15"
    touch "$STATE_DIR/question-15/preflight-started"
    limactl shell cka-cp sudo cat /etc/kubernetes/manifests/kube-apiserver.yaml > "$STATE_DIR/question-15-apiserver.yaml"
    limactl shell cka-cp sudo stat -c '%a %u %g' /etc/kubernetes/manifests/kube-apiserver.yaml > "$STATE_DIR/question-15-apiserver.meta"
    ;;
  question-16-*) refuse_if_exists ns relative ;;
  question-17-*)
    refuse_if_exists ns nginx-static
    if grep -q 'ckaquestion\.k8s\.local' /etc/hosts; then
      echo "Preflight refused: /etc/hosts already contains ckaquestion.k8s.local." >&2; exit 1
    fi
    ;;
  question-18-*) refuse_if_exists ns patch-ns ;;
  question-19-*) refuse_if_exists ns relative-fawn ;;
  *) echo "Unknown exercise ID: $ID" >&2; exit 2 ;;
esac
touch "$STATE_DIR/preflight-ok"
