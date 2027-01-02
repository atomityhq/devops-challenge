# Use a lightweight official Python image
FROM python:3.12-slim

# Prevent Python from creating unnecessary cache files
ENV PYTHONDONTWRITEBYTECODE=1
ENV PYTHONUNBUFFERED=1

# Configure application port
ENV PORT=8080

# Set working directory
WORKDIR /app

# Create a non-root user
RUN groupadd --system --gid 999 appgroup && \
    useradd --system --uid 999 --gid 999 --no-create-home appuser

# Copy application source code
COPY --chown=appuser:appgroup app/app.py ./app.py

# Switch to non-root user
USER appuser

# Document the container port
EXPOSE 8080

# Start the application
CMD ["python", "app.py"]
