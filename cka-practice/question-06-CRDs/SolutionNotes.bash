# List cert-manager CRDs and save
mkdir -p ./offline-cache/answers
kubectl get crd | grep cert-manager | tee ./offline-cache/answers/resources.yaml

# Save spec subject explain output
kubectl explain certificate.spec.subject | tee ./offline-cache/answers/subject.yaml
