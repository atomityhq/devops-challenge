FROM python:3.13-slim

WORKDIR /app
COPY --chmod=644 app/app.py .

RUN groupadd --gid 10001 appuser \
    && useradd --uid 10001 --gid 10001 --no-create-home appuser

USER 10001:10001

EXPOSE 5000
CMD ["python", "app.py"]
