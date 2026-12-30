FROM python:3.12-slim

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PORT=8080

RUN useradd --uid 10001 --no-create-home --shell /usr/sbin/nologin app

WORKDIR /app
COPY app/app.py .

USER 10001
EXPOSE 8080

STOPSIGNAL SIGINT

CMD ["python", "app.py"]
