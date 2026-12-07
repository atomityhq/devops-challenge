
FROM python:3.12-slim-bookworm

WORKDIR /app

ENV PORT=5000 \
    PYTHONUNBUFFERED=1

RUN groupadd --gid 10001 appuser \
    && useradd --uid 10001 --gid 10001 \
       --no-create-home --shell /usr/sbin/nologin appuser

COPY app/app.py ./app.py

USER 10001:10001

EXPOSE 5000

CMD ["python", "app.py"]
