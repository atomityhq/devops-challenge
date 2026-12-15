FROM python:3.12-slim

# Prevent Python from writing .pyc files (enables readOnlyRootFilesystem) and buffer stdout/stderr
ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PORT=5000

WORKDIR /app

# Create a dedicated non-root user and group
RUN groupadd --gid 10001 appgroup && \
    useradd --uid 10001 --gid appgroup --shell /usr/sbin/nologin --create-home appuser

COPY app/app.py ./app/app.py

RUN chown -R appuser:appgroup /app

USER appuser

EXPOSE 5000

CMD ["python", "app/app.py"]