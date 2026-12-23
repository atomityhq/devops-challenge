FROM python:3.12-slim

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PORT=5000

RUN groupadd --system appgroup && \
    useradd --system --gid appgroup --no-create-home appuser

WORKDIR /app
COPY --chown=appuser:appgroup app/ ./app/
USER appuser

EXPOSE 5000
CMD ["python", "app/app.py"]
