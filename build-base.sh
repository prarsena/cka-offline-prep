#!/usr/bin/env bash
set -euo pipefail

K8S_VERSION="v1.37"
TEMPLATE_FILE="/tmp/cka-base.yaml"

cat <<EOF > "${TEMPLATE_FILE}"
images:
  - location: "https://cloud-images.ubuntu.com/releases/24.04/release/ubuntu-24.04-server-cloudimg-arm64.img"
    arch: "aarch64"

cpus: 2
memory: "2GiB"
disk: "20GiB"

networks:
  - lima: user-v2

provision:
  - mode: system
    script: |
      #!/bin/bash
      set -euxo pipefail
      swapoff -a
      sed -i '/ swap / s/^\(.*\)$/#\1/g' /etc/fstab

      cat <<MOD > /etc/modules-load.d/k8s.conf
      overlay
      br_netfilter
      MOD
      modprobe overlay
      modprobe br_netfilter

      cat <<SYS > /etc/sysctl.d/k8s.conf
      net.bridge.bridge-nf-call-iptables  = 1
      net.bridge.bridge-nf-call-ip6tables = 1
      net.ipv4.ip_forward                 = 1
      SYS
      sysctl --system

      apt-get update
      apt-get install -y apt-transport-https ca-certificates curl gpg containerd
      mkdir -p /etc/containerd
      containerd config default > /etc/containerd/config.toml
      sed -i 's/SystemdCgroup = false/SystemdCgroup = true/g' /etc/containerd/config.toml
      systemctl restart containerd
      systemctl enable containerd

      mkdir -p -m 755 /etc/apt/keyrings
      curl -fsSL "https://pkgs.k8s.io/core:/stable:/${K8S_VERSION}/deb/Release.key" | gpg --dearmor -o /etc/apt/keyrings/kubernetes-apt-keyring.gpg
      echo "deb [signed-by=/etc/apt/keyrings/kubernetes-apt-keyring.gpg] https://pkgs.k8s.io/core:/stable:/${K8S_VERSION}/deb/ /" > /etc/apt/sources.list.d/kubernetes.list

      apt-get update
      apt-get install -y kubelet kubeadm kubectl cri-tools
      apt-mark hold kubelet kubeadm kubectl
      systemctl enable --now kubelet
EOF

limactl delete -f cka-base 2>/dev/null || true
limactl start --name="cka-base" --tty=false "${TEMPLATE_FILE}"
limactl stop cka-base
echo "Golden image 'cka-base' is built and stopped."
