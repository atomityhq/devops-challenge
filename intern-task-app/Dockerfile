FROM python:3.12-slim

ENV PORT=5000

WORKDIR /app

RUN useradd --system --uid 10001 appuser

COPY --chown=appuser:appuser app/app.py ./app.py

USER appuser

EXPOSE 5000

CMD ["python", "-u", "app.py"]
