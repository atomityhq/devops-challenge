# Distroless Python: no shell, no package manager, runs as a numeric non-root
# user (65532). Pinned by digest so CI, kind and EC2 build the exact same base;
# the cost is that security updates mean bumping the digest by hand.
FROM gcr.io/distroless/python3-debian13:nonroot@sha256:ea9e345788506e3b546f48ac256f461ab4c98bd08360878ae27fb1ec500304f0

# The app is a single file with no dependencies, so there is nothing to build
# and no reason for a multi-stage build.
COPY app/app.py /app/app.py

# The app defaults to 5000. Fix it to 8080 here so this file is the one place
# the port is defined: k8s and Terraform both follow it.
ENV PORT=8080
EXPOSE 8080

# Already the default for the :nonroot tag; stated so it is visible here.
USER 65532:65532

# Python running as PID 1 ignores SIGTERM, so `docker stop` and pod deletion
# would wait for the kill timeout. SIGINT raises KeyboardInterrupt and the
# process exits at once.
STOPSIGNAL SIGINT

# The image's entrypoint is the python interpreter.
CMD ["/app/app.py"]
