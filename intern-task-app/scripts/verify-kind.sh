#!/usr/bin/env bash
# Builds the image, deploys it to a throwaway kind cluster and checks it works.
# Uses its own kubeconfig, so your current kubectl context is left alone.
# Set KEEP_CLUSTER=1 to keep the cluster for inspection.
set -euo pipefail

cd "$(dirname "$0")/.."

APP=intern-task-app
IMAGE="$APP:local"
CLUSTER="${CLUSTER:-intern-task-verify}"
LOCAL_PORT="${LOCAL_PORT:-18080}"
WORK_DIR="$(mktemp -d)"
export KUBECONFIG="$WORK_DIR/kubeconfig"
PF_PID=""
CREATED=0

step() { printf '\n==> %s\n' "$*"; }
fail() { printf 'FAIL: %s\n' "$*" >&2; exit 1; }

cleanup() {
  status=$?
  trap - EXIT
  if [ "$status" -ne 0 ] && [ "$CREATED" -eq 1 ]; then
    kubectl get pods -o wide || true
    kubectl describe pods -l "app=$APP" || true
    kubectl logs -l "app=$APP" --tail=50 || true
  fi
  if [ -n "$PF_PID" ]; then kill "$PF_PID" 2>/dev/null || true; fi
  if [ "$CREATED" -eq 1 ] && [ "${KEEP_CLUSTER:-0}" = 1 ]; then
    echo "Cluster kept. KUBECONFIG=$KUBECONFIG"
  else
    if [ "$CREATED" -eq 1 ]; then kind delete cluster --name "$CLUSTER" || true; fi
    rm -rf "$WORK_DIR"
  fi
  exit "$status"
}
trap cleanup EXIT

if kind get clusters 2>/dev/null | grep -qx "$CLUSTER"; then
  fail "kind cluster '$CLUSTER' already exists; delete it or set CLUSTER"
fi

step "Build image"
docker build -t "$IMAGE" .

step "Create cluster and load image"
CREATED=1
kind create cluster --name "$CLUSTER" --wait 120s
kind load docker-image "$IMAGE" --name "$CLUSTER"

step "Apply manifests and wait for Ready"
kubectl apply -f k8s/
kubectl rollout status "deployment/$APP" --timeout=90s
kubectl wait --for=condition=Ready pod -l "app=$APP" --timeout=60s

step "Request through the Service"
kubectl port-forward "svc/$APP" "$LOCAL_PORT:80" >"$WORK_DIR/port-forward.log" 2>&1 &
PF_PID=$!
for _ in $(seq 1 20); do
  grep -q '^Forwarding from' "$WORK_DIR/port-forward.log" && break
  kill -0 "$PF_PID" 2>/dev/null || break
  sleep 0.5
done
grep -q '^Forwarding from' "$WORK_DIR/port-forward.log" \
  || fail "port-forward: $(cat "$WORK_DIR/port-forward.log")"

health="$(curl -fsS --max-time 5 "http://127.0.0.1:$LOCAL_PORT/healthz")"
root="$(curl -fsS --max-time 5 "http://127.0.0.1:$LOCAL_PORT/")"
echo "/healthz -> $health"
echo "/        -> $root"
[ "$health" = "ok" ] || fail "unexpected /healthz body"
[ "$root" = "hello from intern-task" ] || fail "unexpected / body"

step "Stay healthy past the liveness failure window (45s)"
sleep 45
kubectl get pods -l "app=$APP" -o wide
restarts="$(kubectl get pods -l "app=$APP" \
  -o jsonpath='{range .items[*]}{.status.containerStatuses[0].restartCount}{"\n"}{end}')"
if grep -qv '^0$' <<<"$restarts"; then fail "a container restarted or has no status"; fi

# Pod events only: controllers can log harmless races on other objects.
events="$(kubectl get events --field-selector involvedObject.kind=Pod \
  -o jsonpath='{range .items[*]}{.reason}{"\t"}{.message}{"\n"}{end}')"
if grep -E '^(Unhealthy|BackOff|Failed|ErrImage)|ImagePullBackOff' <<<"$events"; then
  fail "warning events found"
fi
echo "No restarts, no image pull errors, no failed probes"

step "PASS"
