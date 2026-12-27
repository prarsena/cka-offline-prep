# Target the local worker instead of the upstream node01 name.
kubectl taint nodes cka-w1 PERMISSION=granted:NoSchedule

kubectl apply -f - <<'EOF'
apiVersion: v1
kind: Pod
metadata:
  name: nginx
spec:
  nodeSelector:
    kubernetes.io/hostname: cka-w1
  containers:
  - name: nginx
    image: nginx:1.27.2
    imagePullPolicy: IfNotPresent
  tolerations:
  - key: PERMISSION
    operator: Equal
    value: granted
    effect: NoSchedule
EOF

# Optional negative test: this pod remains Pending because it targets cka-w1
# but does not tolerate the PERMISSION taint.
kubectl apply -f - <<'EOF'
apiVersion: v1
kind: Pod
metadata:
  name: nginx-fail
spec:
  nodeSelector:
    kubernetes.io/hostname: cka-w1
  containers:
  - name: nginx
    image: nginx:1.27.2
    imagePullPolicy: IfNotPresent
EOF
