FROM python:3.12-slim@sha256:df5f432ededef71dda688441d1e57f631b2427541ac6cce5cf65da41745d3f76

ENV PORT=5000

RUN groupadd --gid 10001 appgroup && \
    useradd --uid 10001 \
            --gid appgroup \
            --no-create-home \
            --shell /usr/sbin/nologin \
            appuser

WORKDIR /app

COPY app/app.py .

USER 10001:10001

EXPOSE 5000

CMD ["python", "app.py"]
