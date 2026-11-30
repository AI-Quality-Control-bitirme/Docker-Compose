FROM python:3.12-slim

WORKDIR /app

COPY AIP-Service/requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY AIP-Service/ .

EXPOSE 8000

CMD ["python", "-m", "app"]
