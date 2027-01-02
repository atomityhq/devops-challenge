FROM python:3.12-slim

WORKDIR /app

RUN useradd --create-home appuser

COPY --chown=appuser:appuser app/app.py .

USER appuser

EXPOSE 5000

CMD ["python", "app.py"]
