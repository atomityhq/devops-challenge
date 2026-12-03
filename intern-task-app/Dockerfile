FROM python:3.12-slim

WORKDIR /app

# Create a non-root user
RUN useradd --create-home --uid 10001 appuser

# Copy the application
COPY --chown=appuser:appuser app/app.py ./app.py

# Application configuration
ENV PORT=8080

EXPOSE 8080

# Run as non-root
USER appuser

CMD ["python", "app.py"]
