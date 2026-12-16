FROM python:3.12-slim-bookworm

WORKDIR /app

RUN groupadd --gid 10001 app && useradd --uid 10001 --gid 10001 --no-create-home --no-log-init --shell /usr/sbin/nologin app

COPY app/app.py ./app.py

USER 10001:10001

ARG PORT=5000
ENV PORT=${PORT}
EXPOSE ${PORT}

CMD ["python","app.py"]
