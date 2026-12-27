#!/usr/bin/env bash
set -euo pipefail
CKA_PROJECT_ROOT="${CKA_PROJECT_ROOT:-$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)}"
fail() { echo "FAIL: $*" >&2; exit 1; }
echo "Validating exercise 09"
limactl shell cka-cp sudo systemctl is-active --quiet cri-docker.socket
limactl shell cka-cp sudo systemctl is-active --quiet cri-docker.service
limactl shell cka-cp sudo test -x /usr/bin/cri-dockerd
for setting in 'net.bridge.bridge-nf-call-iptables=1' 'net.ipv6.conf.all.forwarding=1' 'net.ipv4.ip_forward=1' 'net.netfilter.nf_conntrack_max=131072'; do key="${setting%%=*}" expected="${setting#*=}"; actual="$(limactl shell cka-cp sudo sysctl -n "$key")"; [[ "$actual" == "$expected" ]] || fail "$key is $actual, expected $expected"; done
sysctl_config="$(limactl shell cka-cp sudo cat /etc/sysctl.d/kube.conf)"
for setting in 'net.bridge.bridge-nf-call-iptables=1' 'net.ipv6.conf.all.forwarding=1' 'net.ipv4.ip_forward=1' 'net.netfilter.nf_conntrack_max=131072'; do
  grep -Fxq "$setting" <<<"$sysctl_config" || fail "persistent sysctl config is missing $setting"
done

echo "PASS: exercise 09 outcomes verified"
