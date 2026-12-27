#!/usr/bin/env bash
set -euo pipefail
kubectl delete namespace nginx-static --ignore-not-found
if grep -Fxq '127.0.0.1 ckaquestion.k8s.local' /etc/hosts; then
  sudo python3 -c 'from pathlib import Path; p=Path("/etc/hosts"); lines=p.read_text().splitlines(); wanted="127.0.0.1 ckaquestion.k8s.local"; kept=[line for line in lines if line.strip() != wanted]; p.write_text("\n".join(kept)+"\n")'
fi
