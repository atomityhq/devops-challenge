FROM python:3.12-slim

WORKDIR /app

RUN useradd --create-home appuser

COPY app.py .

ENV PORT=5000

EXPOSE 5000

RUN chown -R appuser:appuser /app

USER appuser

CMD [ "python", "-u", "app.py"  ]