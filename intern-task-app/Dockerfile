FROM python:3.12-slim

WORKDIR /app

RUN useradd --system --uid 10001 appuser

COPY app/app.py .

ENV PORT=8080

ENV PYTHONBUFFERED=1

USER appuser

EXPOSE 8080

CMD ["python", "app.py"]
