FROM python:3.12-slim

# tini runs as PID 1 so SIGTERM is forwarded and the container stops promptly.
RUN apt-get update && apt-get install -y --no-install-recommends tini \
    && rm -rf /var/lib/apt/lists/*

# Unprivileged user the container runs as.
RUN useradd --uid 10001 --no-create-home --shell /usr/sbin/nologin app

WORKDIR /app
COPY app/app.py .

# The app itself defaults to 5000; override it here so the container port, probes
# and Service targetPort all point at one documented value.
ENV PORT=8080 PYTHONUNBUFFERED=1 PYTHONDONTWRITEBYTECODE=1
EXPOSE 8080

USER 10001
ENTRYPOINT ["/usr/bin/tini", "--"]
CMD ["python", "app.py"]
