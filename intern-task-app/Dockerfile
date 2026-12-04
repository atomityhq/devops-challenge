FROM python:3.14-slim

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PORT=5000

WORKDIR /app

RUN groupadd --system --gid 10001 appuser && \
    useradd --system --uid 10001 --gid appuser \
    --no-create-home --shell /usr/sbin/nologin appuser && \
    chown -R appuser:appuser /app

COPY --chown=10001:10001 app/ ./app/

USER 10001:10001

EXPOSE 5000

CMD ["python", "app/app.py"]
