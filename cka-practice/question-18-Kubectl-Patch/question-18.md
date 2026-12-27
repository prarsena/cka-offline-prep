# kubectl patch — Resource Limits

## Context

A Deployment named `resource-app` exists in namespace `patch-ns`. Its current
resource limits are too low:

- CPU limit: `200m`
- Memory limit: `256Mi`

## Task
Use only `kubectl patch` (not `kubectl edit` or `kubectl apply`):

1. Update the `nginx` container's CPU limit to `500m`.
2. Update its memory limit to `512Mi`.

## Constraints

- Use `kubectl patch` for both changes.
- Do not change CPU or memory requests.
- Keep the Deployment available with 2 replicas.

## Verification

Run the following command to inspect the resource settings:

```bash
kubectl get deployment resource-app -n patch-ns \
  -o jsonpath='{.spec.template.spec.containers[0].resources}' | python3 -m json.tool
```

Expected output:

```json
{
  "limits": { "cpu": "500m", "memory": "512Mi" },
  "requests": { "cpu": "100m", "memory": "128Mi" }
}
```
