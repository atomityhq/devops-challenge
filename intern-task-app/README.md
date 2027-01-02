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
## Implementation Notes

### Docker Image

- Uses the official `python:3.12-slim` base image for a lightweight runtime.
- Configures the application to listen on port `8080` through the `PORT` environment variable.
- Runs as a dedicated non-root user with UID `999` and GID `999`.
- Disables Python bytecode generation and enables unbuffered output.

### Kubernetes Deployment

- Runs two replicas for basic availability.
- Uses `IfNotPresent` because the image is built locally and loaded into the Kind cluster.
- Configures readiness and liveness probes against `/healthz`.
- Defines CPU and memory requests and limits.
- Runs with a restrictive security context, including non-root execution, disabled privilege escalation, and dropped Linux capabilities.
- Exposes the application through a ClusterIP Service on port `80`, targeting container port `8080`.

### Local Verification

The Docker image was built successfully:

```bash
docker build -t intern-task-app:local ./intern-task-app
```

The image was loaded into the Kind cluster, and the Kubernetes resources were deployed:

```bash
kind load docker-image intern-task-app:local --name intern-task
kubectl apply -f intern-task-app/k8s/
kubectl rollout status deployment/intern-task-app --timeout=120s
kubectl get pods
kubectl get svc intern-task-app
```

The application was tested through port forwarding:

```bash
kubectl port-forward svc/intern-task-app 8080:80
```

In another terminal:

```bash
curl -i http://localhost:8080/
curl -i http://localhost:8080/healthz
```

Both endpoints returned HTTP 200 with the expected responses:

- `/` returned `hello from intern-task`.
- `/healthz` returned `ok`.

Ten consecutive homepage requests also returned the expected response. The running Kubernetes container was verified to use non-root UID and GID `999`.
