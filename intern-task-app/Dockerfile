# intern-task-app image
#
# The app (app/app.py) is pure Python standard library - no dependencies, no
# build step. So there is nothing for a multi-stage build to compile or strip:
# the runtime stage would be byte-for-byte the same image. One stage, kept small
# by using the Alpine Python base (~50 MB) and by not installing anything.
FROM python:3.12-alpine

# PORT is the app's own contract (app.py reads PORT, defaults to 5000). We pin
# it to 8080 here so the image, the probes and the Service cannot drift apart:
# 8080 is what the container listens on, what EXPOSE documents, what the
# readiness/liveness probes hit and what the Service targetPort points at.
# 8080 is also above 1024, so the unprivileged user below can bind it.
ENV PORT=8080 \
    PYTHONUNBUFFERED=1 \
    PYTHONDONTWRITEBYTECODE=1 \
    PYTHONFAULTHANDLER=1

# Dedicated unprivileged user. Fixed uid/gid (10001) rather than a name-only
# user so the Kubernetes securityContext can pin runAsUser/runAsNonRoot and
# still match the image's owner.
RUN addgroup -g 10001 -S app \
 && adduser  -u 10001 -S -G app -h /app app

WORKDIR /app

# Copy as root, then hand ownership over, so the app user never needs write
# access to its own source (it does not need any - PYTHONDONTWRITEBYTECODE
# stops Python from trying to write .pyc files next to the source, which keeps
# the container working with a read-only root filesystem).
COPY --chown=app:app app/app.py /app/app.py

USER 10001:10001

EXPOSE 8080

# Docker-level healthcheck (docker run / compose). Kubernetes ignores it and
# uses the probes in k8s/deployment.yaml instead, which is why it is duplicated
# there rather than relied on.
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
  CMD python -c "import os,sys,urllib.request; p=os.environ.get('PORT','5000'); sys.exit(0 if urllib.request.urlopen('http://127.0.0.1:%s/healthz' % p, timeout=2).status == 200 else 1)"

# exec form: python is PID 1, so SIGTERM from `docker stop` / kubelet reaches it
# directly and the pod terminates without waiting for the grace period to expire.
CMD ["python", "/app/app.py"]
