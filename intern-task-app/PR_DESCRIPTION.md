# Containerize intern-task-app and deploy it to local Kubernetes

This PR packages the supplied Python service and adds a Deployment and a
ClusterIP Service named `intern-task-app`. The Service selects pods labeled
`app: intern-task-app` and routes port `80` to the named port `http` (`5000`).
The Deployment sets `PORT=5000`, matching the application's default. Both
probes use the same named port as the Service.

## Design choices

- **Image.** `python:3.12-slim-bookworm` provides Python and the standard
  library the app needs. The build copies only `app.py` and needs one stage
  because there are no dependencies to install or compile. `EXPOSE 5000`
  documents the default port. The app still accepts `PORT` at runtime.
- **Local image.** `imagePullPolicy: Never` keeps Kubernetes from contacting
  a registry. Load `intern-task-app:local` into the container runtime of
  each eligible node before applying the manifests. On the two-node
  cluster, the regular workload runs on the worker, which uses containerd.
- **Networking.** ClusterIP gives the app an internal Service on port
  `80` without reserving a port on each node. Port-forwarding provides
  local access for testing.
- **Health checks.** Both probes send HTTP requests to `/healthz` after a
  two-second startup delay. Readiness runs every five seconds and takes
  the endpoint out of Service traffic after three consecutive failures.
  Liveness runs every ten seconds and restarts the container after three
  consecutive failures. Each request has a two-second timeout.
- **Runtime.** The image runs as UID and GID `10001`. The pod enforces
  non-root execution, disables privilege escalation, drops all Linux
  capabilities, uses the runtime's default seccomp profile, and mounts
  a read-only root filesystem. The app makes no Kubernetes API calls, so
  it does not need a mounted service account token.
- **Resources.** CPU and memory requests of `25m` and `32Mi` give the
  scheduler a starting point for placement. Limits of `200m` and `64Mi`
  bound the demo's resource usage on a shared node.

## Verification

I built the submitted Dockerfile and ran it with a read-only root filesystem,
all capabilities dropped, and privilege escalation disabled. Both the
default port (`5000`) and `PORT=8080` returned HTTP 200 with the expected
bodies. `docker exec <container> id` reported UID and GID `10001`.
Docker Hub returned HTTP 403 during the final build, so I used a
checksum-verified local copy of the same Python base image.

I ran `kubectl apply --dry-run=server --validate=strict -f k8s/` against
Kubernetes v1.34.13. For the live check, I used a temporary namespace
with the submitted Service and a copy of the Deployment. I changed the
image tag and added a node selector and toleration so the test could
use the rebuilt image loaded on the control plane. I ran

```bash
kubectl -n intern-app-final-verify rollout status deployment/intern-task-app --timeout=60s
kubectl -n intern-app-final-verify get pod,svc,endpointslice -o wide
kubectl -n intern-app-final-verify port-forward svc/intern-task-app 18083:80

# In a second terminal
curl -fsS http://127.0.0.1:18083/healthz
curl -fsS http://127.0.0.1:18083/
```

The pod became ready with zero restarts and no probe warnings. The
EndpointSlice pointed to port `5000`. Both the Service DNS name and
the port-forward returned `ok` for `/healthz` and `hello from intern-task`
for `/`. I also checked that no service account token was mounted.

In an earlier kind test, the original probes ran before Python was listening
and recorded a readiness warning. A repeat with the two-second delay started
without that warning. During a controlled test of an unresponsive server,
readiness marked the endpoint unavailable, liveness restarted the container
once, and both endpoints recovered.

## Reproduce on kind

From `intern-task-app/`, run the following against a new local cluster.

```bash
docker build -t intern-task-app:local .
kind create cluster --name intern-task
kind load docker-image intern-task-app:local --name intern-task
kubectl --context kind-intern-task apply --validate=strict -f k8s/
kubectl --context kind-intern-task rollout status deployment/intern-task-app --timeout=60s
kubectl --context kind-intern-task port-forward svc/intern-task-app 8080:80

# In a second terminal
curl -fsS http://127.0.0.1:8080/healthz  # ok
curl -fsS http://127.0.0.1:8080/         # hello from intern-task
```
