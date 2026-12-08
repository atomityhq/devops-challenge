FROM python:3.12-slim

WORKDIR /app

COPY app/app.py .

EXPOSE 5000

RUN useradd --create-home appuser

USER appuser

CMD ["python", "app.py"]
