# Create namespace
kubectl create namespace argocd

# The chart is staged by ./scripts/prepare-offline.sh.
CHART="./offline-cache/helm/argocd/argo-cd-7.7.3.tgz"
helm install argocd "$CHART" --set crds.install=false --namespace argocd
mkdir -p ./offline-cache/answers
helm template argocd "$CHART" --set crds.install=false --namespace argocd > ./offline-cache/answers/argo-helm.yaml
cat ./offline-cache/answers/argo-helm.yaml
