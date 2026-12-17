
FROM python:3.12-slim

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PORT=8080

WORKDIR /app

RUN useradd --system --no-create-home appuser

COPY app/app.py ./app.py

USER appuser

EXPOSE 8080

CMD ["python", "app.py"]