# Implementation — Intern Task App

## Overview

This implementation containerizes the provided Python HTTP application and deploys it to a local Kubernetes cluster using kind. The original application source code remains unchanged.

## Architecture

- Container runtime: Docker
- Base image: Python 3.12 Slim
- Kubernetes environment: kind
- Kubernetes version: v1.37.0
- Application port: 5000
- Service type: ClusterIP
- Service port: 80
- Application replicas: 2

## Engineering Decisions

### Containerization

The Python slim base image was selected to reduce unnecessary packages while maintaining compatibility with the application. Since the application uses only the Python standard library, no dependency installation or multi-stage build is required.

The container runs as a dedicated non-root user with UID and GID 10001.

### Image Management

The image is built locally and loaded directly into the kind cluster. The `Never` image pull policy ensures Kubernetes uses the locally available image without attempting to contact an external container registry.

### Reliability

Two replicas provide application-level redundancy. HTTP readiness and liveness probes use the `/healthz` endpoint.

Readiness probes determine whether a container should receive Service traffic, while liveness probes allow Kubernetes to restart repeatedly unhealthy containers.

### Resource Management

Each container is configured with the following resource allocations:

| Resource | Request | Limit |
|---|---|---|
| CPU | 50m | 200m |
| Memory | 32Mi | 128Mi |

These are initial resource allocations appropriate for a lightweight application and have not been established through load testing.

### Security

The implementation uses non-root execution and a RuntimeDefault seccomp profile. Additional container security restrictions are defined in the Deployment manifest.

## Deployment Instructions

Execute the following commands from the `intern-task-app` directory:

```bash
docker build -t intern-task-app:local .
kind create cluster --name intern-task
kind load docker-image intern-task-app:local --name intern-task
kubectl apply -f k8s/
kubectl rollout status deployment/intern-task-app --timeout=60s
kubectl get all
```

Start port forwarding:

```bash
kubectl port-forward svc/intern-task-app 8080:80
```

In a separate terminal, verify the application:

```bash
curl -fsS http://localhost:8080/healthz
curl -fsS http://localhost:8080/
```

On Windows PowerShell, use `curl.exe` instead of `curl`.

## Verification Results

The implementation was tested on December 12, 2026, using a local kind Kubernetes cluster.

| Verification | Observed result |
|---|---|
| Cluster status | Ready |
| Deployment availability | 2/2 replicas |
| Container restarts | 0 |
| Health endpoint | ok |
| Application endpoint | hello from intern-task |
| Non-root execution | UID 10001, GID 10001 |
| Service endpoints | Two application pod endpoints |
| Pod replacement | Successful |
| Deployment rollout | Successfully rolled out |

## Self-Healing Verification

An application pod was manually deleted using `kubectl delete pod`. Kubernetes automatically created a replacement pod, restoring the Deployment to its desired state of two available replicas.

This confirms that the Deployment controller successfully reconciles the desired and actual application states.

## Limitations

The deployment uses a single-node local Kubernetes cluster. Two application replicas provide pod-level redundancy but do not provide node-level high availability.

The health endpoint verifies HTTP server responsiveness rather than external dependency health. Resource allocations have not been validated through load testing.

## Cleanup

To remove the local Kubernetes cluster after testing:

```bash
kind delete cluster --name intern-task
```