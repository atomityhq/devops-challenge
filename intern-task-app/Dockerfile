# Both stages are Debian 13 / Python 3.13, so any compiled wheel installed in
# the builder stays ABI-compatible with the runtime. Digests are multi-arch.
FROM python:3.13-slim-trixie@sha256:8ecf205d1da0963036b80808e1d91b2a92c6eb305ecf9e663b5b4934e33d0f1f AS builder

WORKDIR /build

# Dependency layer: rebuilt only when requirements.txt changes.
COPY requirements.txt .
RUN mkdir /deps \
    && pip install --no-cache-dir --disable-pip-version-check --root-user-action=ignore \
        --target=/deps -r requirements.txt

FROM gcr.io/distroless/python3-debian13:nonroot@sha256:ea9e345788506e3b546f48ac256f461ab4c98bd08360878ae27fb1ec500304f0

WORKDIR /app

# PORT restates the app's own default so the image documents what it binds to.
ENV PORT=5000 \
    PYTHONPATH=/deps \
    PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1

COPY --from=builder /deps /deps
COPY app/ /app/

# Numeric, because runAsNonRoot cannot verify a user given by name.
USER 65532:65532

EXPOSE 5000

# Python runs as PID 1 and installs no SIGTERM handler, so the kernel would
# discard SIGTERM and every stop would wait for SIGKILL. Python does handle SIGINT.
STOPSIGNAL SIGINT

# The base image's entrypoint is the Python interpreter.
CMD ["/app/app.py"]
