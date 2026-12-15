# intern-task-app: what was done

I added a Dockerfile, `k8s/deployment.yaml` and `k8s/service.yaml`. The app
comes up on a local kind cluster with no manual patching after `kubectl apply`.

## Files added

- `Dockerfile`: builds the image
- `k8s/deployment.yaml`: runs the app in a pod
- `k8s/service.yaml`: exposes the pod on port 80

## Dockerfile

- Base image `python:3.12-slim`: the app has no dependencies, so a small
  official image is enough.
- `ENV PORT=5000` sets the port explicitly, so the app and the manifests
  use the same value.
- Runs as a non-root user (`moheddine`, uid `10001`).
- `PYTHONUNBUFFERED=1` so logs show up immediately.

## Deployment

- Named `intern-task-app`, pods labeled `app: intern-task-app`.
- `PORT=5000` is set as an env var and matches `containerPort`.
- `imagePullPolicy: Never`: the image only exists on the cluster node
  (loaded with `kind load`), so Kubernetes must not try to pull it. If the
  image is missing, the pod fails loudly instead of hitting a registry.
- **securityContext**: `runAsNonRoot`, no privilege escalation, read-only root
  filesystem, all capabilities dropped. The app only listens on a port and
  writes nothing, so it needs none of these privileges.
- **readinessProbe**: `GET /healthz` on the named port `http`. The pod only
  receives Service traffic once it answers, and it's taken out of the
  endpoints if it stops answering.
- **livenessProbe**: `GET /healthz` on the same port. Kubernetes restarts the
  container if the app hangs. It has a 5s initial delay and tolerates 3
  failures, so a slow start doesn't cause a restart loop.
- **Resources**: requests of 25m CPU and 32Mi memory give the scheduler a
  baseline. A 128Mi memory limit stops a leak from starving the node. There
  is no CPU limit, to avoid throttling a tiny app for no benefit.

## Service

- Named `intern-task-app`, selects `app: intern-task-app`.
- Port `80` -> `targetPort: http` (the container's 5000).

## How I tested it

```bash
cd intern-task-app

# 1. Build and run the image directly
docker build -t intern-task-app:local .
docker run --rm -p 8080:5000 intern-task-app:local
curl -sf localhost:8080/healthz   # ok

# 2. Deploy to a local kind cluster
kind create cluster --name intern-task
kind load docker-image intern-task-app:local --name intern-task
kubectl apply -f k8s/
kubectl rollout status deployment/intern-task-app --timeout=60s

# 3. Call it through the Service
kubectl port-forward svc/intern-task-app 8080:80 &
curl -sf localhost:8080/healthz   # ok
curl -sf localhost:8080/          # hello from intern-task

# 4. Clean up
kind delete cluster --name intern-task
```

Result: the container ran as uid 10001, the pod was `1/1 Running` with 0
restarts, the Service endpoint was `<pod-ip>:5000`, and both URLs returned
the expected text.

## Limitations

- `/healthz` is static, so the probes only catch a dead process or closed
  port, not a broken app.
- I did not run `kubeconform` (the CI schema check) locally.
