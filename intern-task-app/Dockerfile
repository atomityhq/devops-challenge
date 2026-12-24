# Stage 1: fail the build early if the code doesn't compile
FROM python:3.13-alpine@sha256:b47659d21a60135f52f162f9a9234784dcef99bdbaf6cd57c8486bfd0eddb29d AS build
WORKDIR /build
COPY app/app.py .
RUN python -m py_compile app.py

# Stage 2: runtime with no shell and no package manager
FROM gcr.io/distroless/python3-debian13:nonroot@sha256:ea9e345788506e3b546f48ac256f461ab4c98bd08360878ae27fb1ec500304f0
WORKDIR /app
COPY --from=build --chmod=0444 /build/app.py .
ENV PORT=8080
USER 65532:65532
EXPOSE 8080
# As PID 1, Python ignores SIGTERM
STOPSIGNAL SIGINT
ENTRYPOINT ["/usr/bin/python3", "-I", "/app/app.py"]
