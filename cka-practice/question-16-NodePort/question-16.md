# NodePort Service
There is a Deployment named `nodeport-deployment` in the `relative` namespace.

## Tasks
1. Configure the Deployment to expose port `80` with name `http` and protocol
   `TCP`.
2. Create a Service named `nodeport-service` exposing container port `80` over
   TCP with NodePort `30080`.
3. Configure the Service to expose the individual Pods using NodePort.
