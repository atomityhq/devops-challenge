# Build stage: checks the code, so a syntax error fails the build
FROM python:3.11-slim-bookworm AS build
WORKDIR /src
COPY app/app.py .
RUN python -m py_compile app.py

# Runtime stage: the only part we ship, with no shell or pip
FROM gcr.io/distroless/python3-debian12:nonroot
WORKDIR /app
COPY --from=build /src/app.py .
ENV PORT=8080
EXPOSE 8080
#non root user
USER 65532:65532
STOPSIGNAL SIGINT
CMD ["app.py"]