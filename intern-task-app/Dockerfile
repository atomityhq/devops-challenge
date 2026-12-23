FROM python:3.13-slim

ENV PYTHONUNBUFFERED=1 \
    PYTHONDONTWRITEBYTECODE=1

RUN useradd --uid 10001 --no-create-home --shell /usr/sbin/nologin app

WORKDIR /app
COPY app/app.py .

USER 10001

ENV PORT=5000
EXPOSE 5000

STOPSIGNAL SIGINT

CMD ["python", "app.py"]
