
FROM python:3.13-slim

ENV PORT=5000
ENV PYTHONDONTWRITEBYTECODE=1
ENV PYTHONUNBUFFERED=1

WORKDIR /app

RUN useradd --uid 10001 \
    --user-group \
    --no-create-home \
    --shell /usr/sbin/nologin appuser

COPY --chown=appuser:appuser app/app.py ./app.py

USER 10001:10001

EXPOSE 5000

CMD ["python", "app.py"]
