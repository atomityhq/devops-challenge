# Dockerfile for intern-task-app
FROM python:3.12-alpine

# Set the port and disable Python output buffering and bytecode generation
ENV PORT=8080 \
    PYTHONUNBUFFERED=1 \
    PYTHONDONTWRITEBYTECODE=1

# Set the working directory inside the container
WORKDIR /srv

# Copy the application file from the build context into the image
COPY app/app.py .

# Run the application as a non-root user
USER 10001:10001

# Document the port the application uses
EXPOSE 8080

# Start the application when the container launches
CMD ["python3", "app.py"]
