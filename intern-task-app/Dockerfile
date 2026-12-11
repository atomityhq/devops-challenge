FROM python:3.13-slim
WORKDIR /app
COPY app/app.py ./app.py
USER 10001:10001
EXPOSE 5000
CMD ["python", "app.py"]