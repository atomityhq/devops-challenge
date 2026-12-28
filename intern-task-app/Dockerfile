FROM python:3.12-slim

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PORT=8080

WORKDIR /app

RUN groupadd --system --gid 10001 app \
    && useradd --system --uid 10001 --gid app \
       --home-dir /app --no-create-home --shell /usr/sbin/nologin app

COPY app/ ./app/

USER 10001:10001

EXPOSE 8080

CMD ["python", "-u", "app/app.py"]
