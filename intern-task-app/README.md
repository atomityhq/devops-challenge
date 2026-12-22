# Intern Task App – Docker & Kubernetes Deployment

## Project Overview

This project containerizes and deploys a lightweight Python HTTP application to a local Kubernetes cluster using Docker and Kind.

The implementation demonstrates containerization, Kubernetes workload management, service networking, health monitoring, resource management, and container security.

## Architecture

```text
Python HTTP Application
        |
        v
    Dockerfile
        |
        v
intern-task-app:local
        |
        v
    Kind Cluster
        |
        v
Kubernetes Deployment
    (2 Replicas)
        |
        v
  Application Pods
        |
        v
 Kubernetes Service
       Port 80
        |
        v
 Container Port 8080
```

## Technologies Used

- Python 3.12
- Docker
- Kubernetes
- Kind (Kubernetes in Docker)
- kubectl
- YAML
- Git and GitHub

## Project Structure

```text
intern-task-app/
├── app/
│   └── app.py
├── k8s/
│   ├── deployment.yaml
│   └── service.yaml
├── screenshots/
├── Dockerfile
└── README.md
```

## Docker Implementation

The application is packaged using the official `python:3.12-slim` image.

Implementation decisions:

- Lightweight base image to reduce unnecessary image contents.
- Application runs on port 8080.
- A dedicated non-root user (`appuser`, UID 10001) runs the application.
- No external Python dependencies are required.

### Build the Docker image

```bash
docker build -t intern-task-app:local .
```

### Run the container

```bash
docker run --rm -p 8080:8080 -e PORT=8080 intern-task-app:local
```

### Test the application

```bash
curl http://localhost:8080/healthz
curl http://localhost:8080/
```

Expected responses:

```text
ok
hello from intern-task
```

## Kubernetes Implementation

### Deployment

The Kubernetes Deployment:

- Is named `intern-task-app`.
- Maintains two application replicas.
- Uses the locally built Docker image.
- Uses `IfNotPresent` as the image pull policy.
- Configures readiness and liveness probes against `/healthz`.
- Defines CPU and memory requests and limits.

### Service

A ClusterIP Service exposes the application internally within the cluster.

| Setting | Value |
|---|---|
| Service name | intern-task-app |
| Service type | ClusterIP |
| Service port | 80 |
| Container target port | 8080 |

### Health Monitoring

Both probes use the application's `/healthz` endpoint.

- Readiness probe determines whether a Pod should receive traffic.
- Liveness probe determines whether Kubernetes should restart an unhealthy container.

## Deployment Instructions

### 1. Build the image

```bash
docker build -t intern-task-app:local .
```

### 2. Create a Kind cluster

```bash
kind create cluster --name intern-task
```

### 3. Load the image into Kind

```bash
kind load docker-image intern-task-app:local --name intern-task
```

### 4. Deploy the application

```bash
kubectl apply -f k8s/
```

### 5. Verify the deployment

```bash
kubectl get deployments
kubectl get pods
kubectl get services
```

### 6. Check rollout status

```bash
kubectl rollout status deployment/intern-task-app --timeout=60s
```

### 7. Access the application

```bash
kubectl port-forward svc/intern-task-app 8080:80
```

In another terminal:

```bash
curl -sf localhost:8080/healthz
curl -sf localhost:8080/
```

## Container Security Verification

The application runs as a non-root Linux user.

Verify the container identity:

```bash
kubectl exec deployment/intern-task-app -- id
```

Expected output includes:

```text
uid=10001(appuser) gid=10001(appuser)
```

## Resource Management

The Deployment defines the following resource settings per container:

| Resource | Request | Limit |
|---|---:|---:|
| CPU | 100m | 250m |
| Memory | 64Mi | 128Mi |

## Verification Results

The following were successfully verified on the local Kind cluster:

- Docker image built successfully.
- Application endpoints returned the expected responses.
- Kind control-plane node reached Ready status.
- Two Kubernetes Pods reached Running and Ready status.
- Kubernetes Service was created successfully.
- Deployment rollout completed successfully.
- Application was accessible through Kubernetes port forwarding.
- Application ran under a non-root user.

## Screenshots

Implementation evidence is available in the `screenshots/` directory:

1. `01-intern-task-app-docker-image-built.png`
2. `02-intern-task-app-container-running.png`
3. `03-intern-task-app-endpoint-tests.png`
4. `04-intern-task-kind-cluster-ready.png`
5. `05-intern-task-app-kubernetes-deployment-success.png`
6. `06-intern-task-app-kubernetes-service-verification.png`
7. `07-intern-task-app-nonroot-container-security.png`

## Key Learnings

This challenge provided practical experience with:

- Building and running Docker images.
- Deploying containerized applications to Kubernetes.
- Managing replicas using Deployments.
- Configuring Kubernetes Services and port mapping.
- Implementing readiness and liveness probes.
- Managing local container images with Kind.
- Applying container security best practices.
- Verifying application availability through Kubernetes networking.