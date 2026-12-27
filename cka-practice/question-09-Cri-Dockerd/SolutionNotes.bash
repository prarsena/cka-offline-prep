# Run these commands inside cka-cp (limactl shell cka-cp):
STAGE_DIR="$HOME/cka-q9"
sudo tar -xzf "$STAGE_DIR/cri-dockerd.tgz" --strip-components=1 -C "$STAGE_DIR"
sudo install -m 755 "$STAGE_DIR/cri-dockerd" /usr/bin/cri-dockerd
sudo install -m 644 "$STAGE_DIR/cri-docker.service" /etc/systemd/system/
sudo install -m 644 "$STAGE_DIR/cri-docker.socket" /etc/systemd/system/
sudo systemctl daemon-reload
sudo systemctl enable --now cri-docker.socket cri-docker.service
sudo systemctl status cri-docker.service

# Set sysctl (make persistent)
sudo tee /etc/sysctl.d/kube.conf >/dev/null <<'EOF'
net.bridge.bridge-nf-call-iptables=1
net.ipv6.conf.all.forwarding=1
net.ipv4.ip_forward=1
net.netfilter.nf_conntrack_max=131072
EOF
sudo sysctl --system
