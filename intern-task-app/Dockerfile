# Python standard-library app: no dependencies to install.
FROM python:3.12-slim-bookworm

ENV PYTHONUNBUFFERED=1 \
    PYTHONDONTWRITEBYTECODE=1 \
    PORT=5000

WORKDIR /app
COPY app/app.py ./app.py

USER 10001:10001
EXPOSE 5000
CMD ["python", "app.py"]
