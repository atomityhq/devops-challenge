# intern-task-app

`app/app.py` is a tiny, dependency-free Python HTTP service. There's no
Dockerfile and no Kubernetes manifests yet — that's the task.

## Your task

Fork this repo, add what's missing, and open a PR back against `main`.
Everything for this task lives under `intern-task-app/` — you don't need
to touch anything outside this folder:

- A `Dockerfile` that builds and runs the app.
- `k8s/deployment.yaml` and `k8s/service.yaml` that deploy it.

### The app, as given

- Reads its listen port from the `PORT` environment variable, defaulting to
  `5000` if unset. Whether you override that default in your Dockerfile is
  your call — just make sure everything downstream (container port, health
  probes, Service `targetPort`) agrees with whatever the app actually binds
  to at runtime.
- Serves `/healthz` (returns `200 ok`) and `/` (returns `200`, some text).

### Requirements

- **Deployment** named `intern-task-app`, pods labeled `app: intern-task-app`,
  with a readiness *and* liveness probe against `/healthz`.
- **Service** named `intern-task-app`, selecting those pods, exposing port
  `80` and routing it to wherever the app is actually listening.
- Set `imagePullPolicy` appropriately — this image only ever exists locally
  (built + `kind load`'d), there's no registry to pull from.
- Everything should come up clean on a stock local cluster: no
  `ImagePullBackOff`, no failing probes, no manual patching after `apply`.

Nice to have, not required — if you want to show more: a non-root user in
the image, resource requests/limits, a multi-stage build. Mention in the PR
if you did any of this and why; we're not docking points for skipping it.

## Verifying it works

Any local Kubernetes works here (`kind`, `k3d`, `minikube`, Docker Desktop's
built-in cluster). Using `kind`:

```bash
docker build -t intern-task-app:local .
kind create cluster --name intern-task
kind load docker-image intern-task-app:local --name intern-task
kubectl apply -f k8s/
kubectl rollout status deployment/intern-task-app --timeout=60s

kubectl port-forward svc/intern-task-app 8080:80 &
curl -sf localhost:8080/healthz   # expect: ok
curl -sf localhost:8080/          # expect: hello from intern-task
```

Run this (or your own equivalent) before opening the PR — don't rely on
the diff looking right by eye.

CI on your PR only checks that the Dockerfile builds and the k8s YAML is
schema-valid — it never spins up a cluster or deploys anything. Passing CI
is not the same as this actually working; the steps above are how you
actually know.

## What we're looking for in the PR

- The verification steps above passing is the baseline, not the bar. We're
  looking at how you made the choices in between: why that base image, why
  that `imagePullPolicy`, whether the probes would actually catch a real
  failure or just rubber-stamp whatever's running.
- Include what you ran to confirm it works in the PR description. We'll
  re-run it ourselves too, but show your work.
- A clear PR description and commits a reviewer could follow matter as much
  as the YAML being correct.

## Running the app directly (without Kubernetes)

```bash
docker build -t intern-task-app:local .
docker run --rm -p 8080:8080 -e PORT=8080 intern-task-app:local
curl localhost:8080/healthz
```




---

## Implementation

The application has been containerized using Docker and
deployed to a local Kubernetes cluster using Minikube.

### Features

- Lightweight Python 3.12 slim base image.
- Non-root container execution.
- Kubernetes Deployment with two replicas.
- ClusterIP Service exposing port 80.
- HTTP readiness and liveness probes.
- CPU and memory requests and limits.
- Container security context and restricted capabilities.

### Prerequisites

- Docker
- kubectl
- Minikube

### 1. Build the Docker image

Run from the intern-task-app directory.

```bash
docker build -t intern-task-app:local .
```

### 2. Test the Docker container

```bash
docker run --rm -d --name intern-task-container -p 127.0.0.1:8080:5000 intern-task-app:local
curl http://127.0.0.1:8080/
curl http://127.0.0.1:8080/healthz
docker stop intern-task-container
```

### 3. Start Kubernetes

```bash
minikube start --driver=docker
minikube image load intern-task-app:local
kubectl get nodes
```

### 4. Deploy the application

```bash
kubectl apply -f k8s/deployment.yaml
kubectl apply -f k8s/service.yaml
kubectl rollout status deployment/intern-task-app
kubectl get all -l app=intern-task-app
```

### 5. Access the application

Run port forwarding in a separate terminal.

```bash
kubectl port-forward --address 127.0.0.1 svc/intern-task-app 9090:80
```

Test the endpoints.

```bash
curl --noproxy "*" -i http://127.0.0.1:9090/
curl --noproxy "*" -i http://127.0.0.1:9090/healthz
```

Expected results:

| Endpoint | Status | Response |
|---|---|---|
| / | 200 OK | hello from intern-task |
| /healthz | 200 OK | ok |

On Windows PowerShell, use curl.exe instead of curl.

### 6. Verify internal Service connectivity

```bash
kubectl exec deployment/intern-task-app -- python -c "import urllib.request; print(urllib.request.urlopen('http://intern-task-app/healthz', timeout=5).read().decode())"
```

### 7. Verify self-healing

```bash
kubectl get pods -l app=intern-task-app
kubectl delete pod POD_NAME
kubectl rollout status deployment/intern-task-app
kubectl get pods -l app=intern-task-app
```

Replace POD_NAME with an existing application pod name.

The ReplicaSet automatically creates a replacement pod
and restores the desired replica count.

### Testing results

- Docker container execution: Passed.
- Kubernetes Deployment rollout: Passed.
- Application endpoint: HTTP 200.
- Health endpoint: HTTP 200.
- Internal Service connectivity: Passed.
- Pod replacement and recovery: Passed.

### Troubleshooting

A connection reset occurred during local port forwarding.
The application was verified directly inside the pod.

Connectivity was restored using port 9090, explicit IPv4
addressing and proxy bypass. No application or Kubernetes
manifest changes were required.

The original connection reset cause was not conclusively
identified.

### Cleanup

Stop port forwarding using Ctrl+C.

```bash
kubectl delete -f k8s/service.yaml
kubectl delete -f k8s/deployment.yaml
minikube stop
```
