FROM python:3.12-slim

WORKDIR /app

COPY Admin-Backend/requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY Admin-Backend/ .
COPY docker/admin-backend/entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

EXPOSE 8001

ENTRYPOINT ["/entrypoint.sh"]
