#!/bin/bash
set -e

if [ "$USE_POSTGRES" = "True" ]; then
  echo "Waiting for postgres..."
  while ! nc -z db 5432; do
    sleep 0.1
  done
  echo "PostgreSQL started"
fi


# Apply database migrations
echo "Applying database migrations..."
python manage.py migrate

# Collect static files (optional, but good practice for Django if we had static files)
# python manage.py collectstatic --noinput

# Start Gunicorn
echo "Starting Gunicorn..."
exec gunicorn core.wsgi:application --bind 0.0.0.0:8000 --workers 3
