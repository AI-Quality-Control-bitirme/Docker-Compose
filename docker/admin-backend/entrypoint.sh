#!/bin/sh
set -eu

i=0
until alembic upgrade head; do
  i=$((i + 1))
  if [ "$i" -ge 30 ]; then
    echo "admin-backend: veritabani migration'i basarisiz" >&2
    exit 1
  fi
  echo "admin-backend: veritabani bekleniyor..."
  sleep 2
done

exec uvicorn app.main:app --host 0.0.0.0 --port 8001
