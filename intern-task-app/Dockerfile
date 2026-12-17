FROM python:3.13-slim-bookworm

WORKDIR /app
COPY app/app.py .

USER 10001:10001
EXPOSE 5000
CMD ["python", "-u", "app.py"]
