# Step 0: find the node's allocatable resources
kubectl describe node | grep -A5 "Allocatable:"
# Example output:
#   Allocatable:
#     cpu:     1
#     memory:  1843520Ki
#
# Convert memory from Ki to Mi: divide by 1024
#   1843520Ki / 1024 = 1800Mi
# CPU is already in cores (1 = 1000m)

# Step 1: pause workload
kubectl scale deployment wordpress --replicas 0

# Step 2: edit deployment
kubectl edit deployment wordpress
# The setup has one init container and one main container per pod. Init
# containers do not run at the same time as the main container, but this task
# asks you to assign both exactly the same resources.
# There are 3 pods and 2 configured containers per pod; use the exercise's
# worked split for each container:
#   CPU:    1000m / 6 ≈ 166m per container
#   Memory: 1800Mi / 6 = 300Mi per container
#
# Set requests slightly under the even split (scheduling headroom) and limits at/near the max:
# resources:
#   requests:
#     cpu: "150m"
#     memory: "250Mi"
#   limits:
#     cpu: "160m"
#     memory: "300Mi"
# Apply the same values to both the init container and the main container in
# spec.template.spec.initContainers[] and spec.template.spec.containers[].

# Step 3: resume replicas
kubectl scale deployment wordpress --replicas 3
kubectl rollout status deployment wordpress
kubectl get pods -l app=wordpress
