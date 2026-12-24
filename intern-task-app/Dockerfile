FROM python:3.13-slim

WORKDIR /app

COPY app/app.py .

USER 10001

ENV PORT=5000

EXPOSE 5000

STOPSIGNAL SIGINT

CMD ["python", "-u", "app.py"]