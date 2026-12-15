FROM python:3.12-slim

# Single source of truth for the port: the app reads PORT, and the k8s
# manifests use the same value (containerPort, probes, Service targetPort).
ENV PORT=5000 \
    PYTHONUNBUFFERED=1

RUN useradd --system --uid 10001 --no-create-home moheddine

WORKDIR /srv
COPY app/app.py .

USER 10001
EXPOSE 5000

CMD ["python", "app.py"]
