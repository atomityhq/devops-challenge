
FROM python:3.12-slim

WORKDIR /app

# Create a non-root user
RUN useradd --create-home appuser

# Copy application
COPY app/app.py .

# Set application port
ENV PORT=8080

# Switch to non-root user
USER appuser

EXPOSE 8080

CMD ["python", "app.py"]
