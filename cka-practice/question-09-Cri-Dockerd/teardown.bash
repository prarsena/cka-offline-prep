#!/usr/bin/env bash
set -euo pipefail
STATE="$CKA_STATE_DIR/question-09/sysctls.before"
if [[ -f "$CKA_STATE_DIR/question-09/preflight-ok" ]]; then
  NODE_HOME="$(limactl shell cka-cp sh -c 'printf %s "$HOME"')"
  if limactl shell cka-cp sudo test -e /etc/systemd/system/cri-docker.service || limactl shell cka-cp sudo test -e /etc/systemd/system/cri-docker.socket; then
    limactl shell cka-cp sudo bash -c '
      for unit in cri-docker.service cri-docker.socket; do
        if [[ -f "/etc/systemd/system/$unit" ]]; then
          if systemctl is-active --quiet "$unit"; then systemctl stop "$unit"; fi
          systemctl disable "$unit"
        fi
      done
    '
  fi
  limactl shell cka-cp sudo bash -c "rm -f /usr/bin/cri-dockerd /etc/systemd/system/cri-docker.service /etc/systemd/system/cri-docker.socket /etc/sysctl.d/kube.conf; rm -rf '${NODE_HOME}/cka-q9'; systemctl daemon-reload"
  if [[ -f "$STATE" ]]; then
    while IFS='=' read -r key value; do
      [[ -n "$key" && -n "$value" ]] && limactl shell cka-cp sudo sysctl -w "$key=$value" >/dev/null
    done < "$STATE"
  fi
fi
