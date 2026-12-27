# WordPress — Properly Size Resource Requests

## Scenario

A WordPress Deployment in namespace `relative-fawn` has 3 replicas.

## Task

Edit the WordPress Deployment so that each Pod's resource requests fairly
divide the node's available resources among the 3 replicas. Do not change
limits.
