# Run inside the control-plane VM: limactl shell cka-cp
sudo crictl ps -a | grep kube-apiserver
sudo crictl logs "$(sudo crictl ps -a --name kube-apiserver -q | head -n 1)" | tail

# Restore the etcd client port to 2379 in the static pod manifest.
sudo sed -i 's/:2380/:2379/g' /etc/kubernetes/manifests/kube-apiserver.yaml

# The kubelet recreates the static pod after the manifest is saved.
