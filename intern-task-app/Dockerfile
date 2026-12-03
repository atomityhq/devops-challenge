FROM python:3.12-alpine
RUN adduser -S -u 10001 appuser
WORKDIR /srv
COPY app/app.py .
ENV PORT=5000
EXPOSE 5000
USER 10001
CMD ["python", "-u", "app.py"]