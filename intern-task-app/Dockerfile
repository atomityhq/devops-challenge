
# Use an official lightweight Python image
FROM python:3.12-slim

# Create a non-root application user
RUN useradd --create-home --uid 10001 appuser

# Set the working directory
WORKDIR /app

# Copy application files and assign ownership
COPY --chown=appuser:appuser app/ ./app/

# Configure application port
ENV PORT=8080

# Document application port
EXPOSE 8080

# Run application as non-root user
USER appuser

# Start the Python application
CMD ["python", "app/app.py"]
