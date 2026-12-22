FROM python:3.14-alpine

# Without a passwd entry, Kubernetes runs UID 10001 with group 0.
RUN addgroup -S -g 10001 app && adduser -S -D -H -u 10001 -G app app

WORKDIR /app
COPY app/app.py .

ENV PORT=8080
EXPOSE 8080

USER 10001:10001

# Python ignores SIGTERM when running as PID 1.
STOPSIGNAL SIGINT

CMD ["python", "app.py"]
