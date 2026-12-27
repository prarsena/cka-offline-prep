# Gateway API
An existing web application is exposed by an Ingress named `web`. Migrate its
configuration to the Kubernetes Gateway API while maintaining HTTPS access.

## Tasks
1. Create a Gateway named `web-gateway` for hostname `gateway.web.k8s.local`.
   Preserve the TLS and listener configuration from Ingress `web`.
2. Create an HTTPRoute named `web-route` for hostname
   `gateway.web.k8s.local`, preserving the existing Ingress routing rules.

Note: The `nginx-class` GatewayClass is already installed.

Video: [Watch](https://youtu.be/G9zispvOCHE)
