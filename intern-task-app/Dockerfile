FROM python:3.13-alpine
WORKDIR /app
COPY --chown=10001:10001 app/app.py ./app.py
USER 10001:10001
EXPOSE 5000
CMD ["python", "-B", "app.py"]
