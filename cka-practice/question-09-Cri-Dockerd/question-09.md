# cri-dockerd

## Task
Set up the pre-staged ARM64 cri-dockerd binary on the control-plane VM.
The offline archive and systemd unit files are staged in `~/cka-q9` on cka-cp.
Install the binary, install the supplied systemd units, and enable/start
cri-docker.socket and cri-docker.service.
Configure these parameters:
1. Set net.bridge.bridge-nf-call-iptables to 1
2. Set net.ipv6.conf.all.forwarding to 1
3. Set net.ipv4.ip_forward to 1
4. Set net.netfilter.nf_conntrack_max to 131072

Video: [Watch](https://youtu.be/ybzo1vXiqjU)
