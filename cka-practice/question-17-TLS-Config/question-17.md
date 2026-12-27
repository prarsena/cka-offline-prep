# TLS Config
An existing Deployment in the `nginx-static` namespace has a ConfigMap that
supports TLSv1.2 and TLSv1.3, along with a TLS Secret.

The Deployment is exposed by a Service named `nginx-static`.

## Task
1. Configure the ConfigMap to support only TLSv1.3.
2. Add `127.0.0.1 ckaquestion.k8s.local` to the macOS `/etc/hosts` file.
3. In a separate terminal, forward the Service:

   ```bash
   kubectl port-forward -n nginx-static svc/nginx-static 18443:443
   ```

4. Verify TLS using the forwarded port:

   ```bash
   curl -vk --tls-max 1.2 https://ckaquestion.k8s.local:18443 # should fail
   curl -vk --tlsv1.3 https://ckaquestion.k8s.local:18443 # should work
   ```
