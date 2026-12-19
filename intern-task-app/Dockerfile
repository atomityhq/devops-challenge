FROM python:3.12-slim

# Flush logs immediately to stdout/stderr and avoid writing .pyc files
ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PORT=5000

WORKDIR /app

# Create a dedicated non-root user and group with explicit numeric IDs
RUN groupadd -r -g 10001 appgroup && useradd -r -u 10001 -g appgroup appuser

# Copy application code with read-only ownership for the app user
COPY --chown=10001:10001 app/ ./app/

# Numeric UID:GID required for Kubernetes runAsNonRoot verification
USER 10001:10001

EXPOSE 5000

CMD ["python", "app/app.py"]
