# Application solution

The unchanged Python application listens on **5000**. The Docker image,
Deployment, named `http` container port and both probes agree on that port;
the Service exposes **80** and targets `http`.

- `python:3.13-slim-bookworm` supplies the standard library without build tools
  or an unnecessary dependency installation. A single stage is sufficient:
  there are no compiled artifacts or build dependencies to discard.
- UID/GID 10001 is non-root. Kubernetes also drops capabilities, disallows
  privilege escalation, uses the runtime seccomp profile and a read-only root
  filesystem, and omits the service-account token.
- `imagePullPolicy: Never` is intentional: this image exists only in the local
  cluster. Build and load the exact `intern-task-app:local` tag before applying.
- Readiness removes an unresponsive pod from Service endpoints. Liveness
  restarts a stalled server. Both make real HTTP requests to `/healthz`.
- CPU and memory requests/limits are small starting values for this tiny
  single-process demo, not production capacity measurements.

## Reproduce

Run from `intern-task-app/` with Docker, kind and kubectl installed:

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
curl -fsS localhost:8080/healthz # ok
curl -fsS localhost:8080/        # hello from intern-task
kubectl --context kind-intern-task exec deploy/intern-task-app -- id -u # 10001
```

Stop port-forward with Ctrl-C, then remove the disposable cluster:

```bash
kind delete cluster --name intern-task
```

For direct Docker use with the README's alternate port:

```bash
docker run --rm -p 8080:8080 -e PORT=8080 intern-task-app:local
```

The base-image tag receives upstream updates; for a production release,
resolve and pin an approved multi-platform digest and automate its refresh.

## Verification evidence

[Passing isolated runtime run](https://github.com/pranavt1wari/devops-challenge/actions/runs/50756275264)
uses kind v0.27.0 / Kubernetes v1.32.2 on an Ubuntu GitHub runner. It builds
and loads the image, applies the unchanged manifests, waits for rollout,
checks both exact HTTP response bodies through Service port-forwarding and
confirms UID 10001. A real SIGSTOP from the node's ancestor PID namespace
then freezes the server: readiness becomes false, liveness restarts the
container, and readiness plus `/healthz` recover. The cluster is deleted
at the end. The temporary verification workflow lives only on the fork's
`codex/verify-devops-challenge` branch, outside the submission diff.

The image also built locally on macOS ARM64. Local kind creation was blocked
by exhausted disk space / Docker read-only storage, so the complete runtime
sequence was executed on the disposable runner instead.
