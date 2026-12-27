#!/usr/bin/env bash
set -euo pipefail

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CACHE_DIR="${PROJECT_ROOT}/offline-cache"
MANIFEST_DIR="${CACHE_DIR}/manifests"
CHART_DIR="${CACHE_DIR}/helm/argocd"
CRI_DIR="${CACHE_DIR}/cri-dockerd"
BIN_DIR="${CACHE_DIR}/bin"
NODES=("cka-cp" "cka-w1" "cka-w2")

fetch() {
  local url="$1"
  local destination="$2"
  mkdir -p "$(dirname "$destination")"
  if [[ ! -s "$destination" ]]; then
    echo "Downloading $(basename "$destination")"
    if ! curl --fail --location --retry 3 --silent --show-error "$url" -o "${destination}.part"; then
      rm -f "${destination}.part"
      return 1
    fi
    mv "${destination}.part" "$destination"
  fi
}

extract_images() {
  awk '
    /^[[:space:]]*image:[[:space:]]*/ {
      sub(/^[[:space:]]*image:[[:space:]]*/, "")
      gsub(/["\047]/, "")
      sub(/[[:space:]#].*/, "")
      if (length($0) && $0 !~ /\$\{/) print
    }
  ' "$@"
}

for tool in curl tar limactl; do
  command -v "$tool" >/dev/null || {
    echo "Required tool not found: $tool" >&2
    exit 1
  }
done

echo "==> Caching manifests, charts, and binaries"
fetch "https://github.com/kubernetes-sigs/metrics-server/releases/download/v0.7.2/components.yaml" \
  "${MANIFEST_DIR}/metrics-server-v0.7.2.yaml"
fetch "https://github.com/cert-manager/cert-manager/releases/download/v1.14.0/cert-manager.crds.yaml" \
  "${MANIFEST_DIR}/cert-manager-crds-v1.14.0.yaml"
fetch "https://raw.githubusercontent.com/projectcalico/calico/v3.28.2/manifests/tigera-operator.yaml" \
  "${MANIFEST_DIR}/calico/tigera-operator-v3.28.2.yaml"
fetch "https://raw.githubusercontent.com/projectcalico/calico/v3.28.2/manifests/custom-resources.yaml" \
  "${MANIFEST_DIR}/calico/custom-resources-v3.28.2.yaml"
fetch "https://github.com/kubernetes-sigs/gateway-api/releases/download/v1.1.0/standard-install.yaml" \
  "${MANIFEST_DIR}/gateway-api-v1.1.0.yaml"
fetch "https://github.com/Mirantis/cri-dockerd/releases/download/v0.3.20/cri-dockerd-0.3.20.arm64.tgz" \
  "${CRI_DIR}/cri-dockerd-0.3.20.arm64.tgz"
fetch "https://raw.githubusercontent.com/Mirantis/cri-dockerd/v0.3.20/packaging/systemd/cri-docker.service" \
  "${CRI_DIR}/cri-docker.service"
fetch "https://raw.githubusercontent.com/Mirantis/cri-dockerd/v0.3.20/packaging/systemd/cri-docker.socket" \
  "${CRI_DIR}/cri-docker.socket"
fetch "https://github.com/argoproj/argo-helm/releases/download/argo-cd-7.7.3/argo-cd-7.7.3.tgz" \
  "${CHART_DIR}/argo-cd-7.7.3.tgz"

HELM_VERSION="v3.16.4"
HELM_ARCHIVE="${CACHE_DIR}/helm-${HELM_VERSION}-darwin-arm64.tar.gz"
fetch "https://get.helm.sh/helm-${HELM_VERSION}-darwin-arm64.tar.gz" "$HELM_ARCHIVE"
mkdir -p "$BIN_DIR" "${CACHE_DIR}/helm-unpack"
tar -xzf "$HELM_ARCHIVE" -C "${CACHE_DIR}/helm-unpack" darwin-arm64/helm
install -m 755 "${CACHE_DIR}/helm-unpack/darwin-arm64/helm" "${BIN_DIR}/helm"
rm -rf "${CACHE_DIR}/helm-unpack"

python3 - "${MANIFEST_DIR}/calico/custom-resources-v3.28.2.yaml" <<'PY'
from pathlib import Path
import sys

path = Path(sys.argv[1])
contents = path.read_text()
old = "cidr: 192.168.0.0/16"
new = "cidr: 10.244.0.0/16"
if old in contents:
    path.write_text(contents.replace(old, new))
elif new not in contents:
    raise SystemExit(f"Expected Calico pool CIDR not found in {path}")
PY

echo "==> Checking that all Lima nodes are running"
for node in "${NODES[@]}"; do
  status="$(limactl list --format '{{.Name}} {{.Status}}' | awk -v name="$node" '$1 == name {print $2}')"
  if [[ "$status" != "Running" ]]; then
    echo "Node $node is not running. Start the cluster with ./spin-up-cluster.sh, then rerun this script." >&2
    exit 1
  fi
done

IMAGE_LIST="${CACHE_DIR}/images.txt"
{
  cat "${PROJECT_ROOT}/offline-assets/images.txt"
  for manifest in \
    "${PROJECT_ROOT}/flannel.yaml" \
    "${MANIFEST_DIR}/metrics-server-v0.7.2.yaml" \
    "${MANIFEST_DIR}/calico/tigera-operator-v3.28.2.yaml"; do
    extract_images "$manifest"
  done
  "${BIN_DIR}/helm" template argocd "${CHART_DIR}/argo-cd-7.7.3.tgz" \
    --namespace argocd --set crds.install=false |
    extract_images
} | sort -u > "$IMAGE_LIST"

echo "==> Pulling $(wc -l < "$IMAGE_LIST" | tr -d ' ') images on each node"
while IFS= read -r image; do
  [[ -n "$image" ]] || continue
  echo "Image: $image"
  for node in "${NODES[@]}"; do
    if limactl shell "$node" sudo crictl --runtime-endpoint unix:///run/containerd/containerd.sock \
      inspecti "$image" </dev/null >/dev/null 2>&1; then
      continue
    fi
    limactl shell "$node" sudo crictl --runtime-endpoint unix:///run/containerd/containerd.sock pull "$image" </dev/null
  done
done < "$IMAGE_LIST"

echo "Offline assets are cached in ${CACHE_DIR}."
