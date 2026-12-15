# Solution — Containerization & Kubernetes Deployment (`intern-task-app`)

## 1. Added Files

- `Dockerfile` — Multi-stage, non-root container build for `app/app.py`.
- `k8s/deployment.yaml` — Kubernetes Deployment with HTTP health probes, security context, and resource bounds.
- `k8s/service.yaml` — ClusterIP Service exposing port `80` and routing to container port `5000`.

## 2. Architectural & Design Decisions

- **Base Image (`python:3.12-slim`) & Multi-Stage Build:** Pinned a specific slim Debian Python tag for reproducible builds and minimal attack surface. Stage 1 validates syntax and pre-compiles `.pyc` bytecode (`compileall`), while Stage 2 copies only the runtime artifacts with `PYTHONUNBUFFERED=1` for immediate log streaming.
- **`imagePullPolicy: IfNotPresent`:** The image (`intern-task-app:local`) is built locally without an external container registry. Setting `IfNotPresent` instructs Kubernetes to use the locally available image directly (compatible with both Docker Desktop Kubernetes and `kind` clusters) without attempting unnecessary remote pulls.
- **Health Probes (`/healthz`):** Configured `httpGet` probes on `/healthz` rather than `tcpSocket` so Kubernetes verifies the HTTP server is actively returning `200 OK` rather than merely holding an open socket:
  - `readinessProbe` (`periodSeconds: 5`, `failureThreshold: 2`): Removes an unresponsive pod from Service endpoints within ~10s.
  - `livenessProbe` (`initialDelaySeconds: 5`, `periodSeconds: 10`, `failureThreshold: 3`): Tolerates brief startup/CPU spikes while restarting a genuinely deadlocked process within ~30s.
- **Security Hardening & Resource Bounds:** Runs as non-root UID/GID `10001` with `readOnlyRootFilesystem: true`, `allowPrivilegeEscalation: false`, `capabilities.drop: ["ALL"]`, and explicit CPU/memory requests (`50m` / `64Mi`) and limits (`250m` / `128Mi`).

## 3. Build, Deploy & Verification Steps

```bash
# 1. Build local image
docker build -t intern-task-app:local .

# 2. Apply Kubernetes manifests (Docker Desktop Kubernetes or local kind cluster)
# Note: If using a standalone kind cluster, load the image first:
# kind load docker-image intern-task-app:local --name intern-task
kubectl apply -f k8s/
kubectl rollout status deployment/intern-task-app --timeout=60s

# 3. Verify endpoints via port-forward
kubectl port-forward svc/intern-task-app 8080:80
curl -sf http://localhost:8080/healthz   # Output: ok
curl -sf http://localhost:8080/          # Output: hello from intern-task
```
## 4. Verification Screenshots

### Pods & Service Status (`kubectl get pods,svc`)
![Pods and Service Status](docs/images/1.png)

### Endpoint Health & Response Verification (`curl`)
![Endpoint Verification](docs/images/2.png)

### Deployment Configuration, Probes & Rollout Status (`kubectl describe deployment`)
![Deployment Details](docs/images/3.png)