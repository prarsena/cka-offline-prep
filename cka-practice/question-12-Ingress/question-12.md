# Ingress

## Task
1. Expose the existing Deployment with a Service named `echo-service`, using
   service port `8080` and type `NodePort`.
2. Create an Ingress named `echo` in the `echo-sound` namespace for
   `http://example.org/echo`.
3. Check Service availability with:

   ```bash
   curl NODEIP:NODEPORT/echo
   ```

An exam may provide a command such as
`curl -o /dev/null -s -w "%{http_code}\n" http://example.org/echo`. That
requires an Ingress controller and a NodeIP-to-`example.org` entry in
`/etc/hosts`.

Video: [Watch](https://youtu.be/sy9zABvDedQ)
