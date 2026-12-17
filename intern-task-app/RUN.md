# Run the app locally

From `intern-task-app/`, with Docker, kind, and kubectl installed:

```bash
docker build -t intern-task-app:local .
kind create cluster --name intern-task
kind load docker-image intern-task-app:local --name intern-task
kubectl --context kind-intern-task apply -f k8s/
kubectl --context kind-intern-task rollout status deployment/intern-task-app --timeout=120s
kubectl --context kind-intern-task port-forward svc/intern-task-app 8080:80
```

In another terminal:

```bash
curl -fsS http://localhost:8080/healthz  # ok
curl -fsS http://localhost:8080/         # hello from intern-task
```

`python:3.13-slim-bookworm` supplies Python without adding a dependency install step. The image runs as UID/GID 10001. The app defaults to port 5000; the Service points at that named port, and both probes hit `/healthz`. Readiness controls when the Pod receives Service traffic. Liveness lets Kubernetes restart a process that stops answering. `imagePullPolicy: Never` uses the image loaded into the cluster and never tries a registry.

When done, stop port-forwarding and run `kind delete cluster --name intern-task`.
