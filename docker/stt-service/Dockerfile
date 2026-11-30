FROM python:3.12-slim

RUN apt-get update \
    && apt-get install -y --no-install-recommends ffmpeg libgomp1 \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

COPY STT-Service/requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY STT-Service/ .
COPY docker/stt-service/entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh \
    && mkdir -p /data/uploads

EXPOSE 8000

ENTRYPOINT ["/entrypoint.sh"]
