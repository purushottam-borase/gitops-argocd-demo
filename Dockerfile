
FROM python:3.12-slim
RUN useradd -m app
WORKDIR /app
COPY app/app.py .
USER app
EXPOSE 8080
CMD ["python", "app.py"]
