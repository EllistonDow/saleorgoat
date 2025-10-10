#!/bin/bash

# Set error handling
set -e

echo "🔥 Stopping containers and removing volumes..."
docker compose down -v

#echo "🏗️  Building containers..."
#docker compose build

echo "🚀 Starting services..."
docker compose up --build -d

echo "⏳ Waiting for services to be ready..."
sleep 30

echo "🔄 Running migrations..."
docker compose exec api python3 manage.py migrate

echo "📦 Populating database..."
docker compose exec api python3 manage.py populatedb

echo "👤 Creating superuser..."
# Load environment variables from backend.env
source backend.env
docker compose exec -e DJANGO_SUPERUSER_EMAIL=${DJANGO_SUPERUSER_EMAIL} -e DJANGO_SUPERUSER_USERNAME=${DJANGO_SUPERUSER_USERNAME} -e DJANGO_SUPERUSER_PASSWORD=${DJANGO_SUPERUSER_PASSWORD} api python3 manage.py createsuperuser --noinput

echo "✅ Setup complete! You can access the admin panel at https://api.saleor.tschenfeng.com/"
