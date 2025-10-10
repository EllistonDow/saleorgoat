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
docker compose exec -e DJANGO_SUPERUSER_EMAIL=web@tschenfeng.com \
-e DJANGO_SUPERUSER_USERNAME=doge \
-e DJANGO_SUPERUSER_PASSWORD=doge.2010 \
api python3 manage.py createsuperuser --noinput

echo "✅ Setup complete! You can access the admin panel at https://api.saleor.tschenfeng.com/"
