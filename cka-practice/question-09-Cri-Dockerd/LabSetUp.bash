#!/usr/bin/env bash
set -euo pipefail

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
ASSET_DIR="${PROJECT_ROOT}/offline-cache/cri-dockerd"
NODE_HOME="$(limactl shell cka-cp sh -c 'printf %s "$HOME"')"
NODE_DIR="${NODE_HOME}/cka-q9"

for asset in \
  "${ASSET_DIR}/cri-dockerd-0.3.20.arm64.tgz" \
  "${ASSET_DIR}/cri-docker.service" \
  "${ASSET_DIR}/cri-docker.socket"; do
  [[ -s "$asset" ]] || {
    echo "Missing cached cri-dockerd asset: $asset" >&2
    echo "Run ./scripts/prepare-offline.sh from the project root while online." >&2
    exit 1
  }
done

limactl shell cka-cp mkdir -p "$NODE_DIR"
limactl copy "${ASSET_DIR}/cri-dockerd-0.3.20.arm64.tgz" "cka-cp:${NODE_DIR}/cri-dockerd.tgz"
limactl copy "${ASSET_DIR}/cri-docker.service" "cka-cp:${NODE_DIR}/cri-docker.service"
limactl copy "${ASSET_DIR}/cri-docker.socket" "cka-cp:${NODE_DIR}/cri-docker.socket"

echo "Staged the ARM64 cri-dockerd archive and systemd units on cka-cp:${NODE_DIR}."
echo "Continue the exercise inside the control-plane VM: limactl shell cka-cp"
