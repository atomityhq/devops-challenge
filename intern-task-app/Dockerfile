FROM python:3.12-slim

WORKDIR /app

COPY app/app.py .

ENV PORT=5000

RUN useradd -m appuser && chown -R appuser:appuser /app
USER appuser

EXPOSE 5000

CMD ["python", "app.py"]