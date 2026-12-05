FROM python:3.12-slim

WORKDIR /app

ENV PYTHONUNBUFFERED=1 \
    PYTHONDONTWRITEBYTECODE=1 \
    PORT=5000

RUN groupadd --system appgroup && \
    useradd --system --gid appgroup --uid 10001 appuser

COPY --chown=appuser:appgroup app/app.py /app/app.py

USER appuser

EXPOSE 5000

CMD ["python", "app.py"]
