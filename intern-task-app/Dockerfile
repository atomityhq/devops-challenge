FROM python:3.12-slim

WORKDIR /app

RUN addgroup --system app && adduser --system --ingroup app app

COPY --chown=app:app app/app.py .

ENV PORT=5000

EXPOSE 5000

USER app

CMD ["python", "app.py"]
