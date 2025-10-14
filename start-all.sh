#!/bin/bash

# Saleor All-in-One Platform Startup Script
# This script starts the complete Saleor platform including:
# - API Backend
# - Dashboard (Admin Panel)
# - Storefront (Customer-facing website)
# - Database (PostgreSQL)
# - Redis (Cache & Message Broker)
# - Worker (Background tasks)
# - Jaeger (Tracing)
# - Mailpit (Email testing)
# - Nginx Proxy Manager (Reverse proxy)

set -e

echo "🚀 Starting Saleor All-in-One Platform..."

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Function to print colored output
print_status() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Check if Docker is running
if ! docker info > /dev/null 2>&1; then
    print_error "Docker is not running. Please start Docker first."
    exit 1
fi

# Check if docker-compose is available
if ! command -v docker-compose &> /dev/null && ! docker compose version &> /dev/null; then
    print_error "Docker Compose is not installed or not available."
    exit 1
fi

# Use docker compose (newer) or docker-compose (older)
if docker compose version &> /dev/null; then
    COMPOSE_CMD="docker compose"
else
    COMPOSE_CMD="docker-compose"
fi

print_status "Using: $COMPOSE_CMD"

# Stop and remove existing containers and volumes
print_status "🔥 Stopping existing containers and removing volumes..."
$COMPOSE_CMD down -v

# Start all services
print_status "🚀 Starting all services..."
$COMPOSE_CMD up -d

# Wait for services to be ready
print_status "⏳ Waiting for services to be ready..."

# Wait for database
print_status "Waiting for database to be healthy..."
timeout=60
while [ $timeout -gt 0 ]; do
    if $COMPOSE_CMD ps db | grep -q "healthy"; then
        print_success "Database is healthy!"
        break
    fi
    sleep 2
    timeout=$((timeout - 2))
done

if [ $timeout -le 0 ]; then
    print_error "Database failed to become healthy within 60 seconds"
    exit 1
fi

# Wait for Redis
print_status "Waiting for Redis to be healthy..."
timeout=60
while [ $timeout -gt 0 ]; do
    if $COMPOSE_CMD ps redis | grep -q "healthy"; then
        print_success "Redis is healthy!"
        break
    fi
    sleep 2
    timeout=$((timeout - 2))
done

if [ $timeout -le 0 ]; then
    print_error "Redis failed to become healthy within 60 seconds"
    exit 1
fi

# Wait for API
print_status "Waiting for API to be healthy..."
timeout=120
while [ $timeout -gt 0 ]; do
    if $COMPOSE_CMD ps api | grep -q "healthy"; then
        print_success "API is healthy!"
        break
    fi
    sleep 5
    timeout=$((timeout - 5))
done

if [ $timeout -le 0 ]; then
    print_warning "API may not be fully healthy, but continuing..."
fi

# Run migrations
print_status "🔄 Running database migrations..."
$COMPOSE_CMD exec -T api python manage.py migrate

# Populate database with sample data
print_status "📦 Populating database with sample data..."
$COMPOSE_CMD exec -T api python manage.py populatedb

# Create superuser
print_status "👤 Creating superuser..."
$COMPOSE_CMD exec -T api python manage.py createsuperuser --noinput --email web@tschenfeng.com --username doge || true

# Build storefront if it doesn't exist
if [ ! -d "./storefront/dist" ]; then
    print_status "🏗️ Building storefront..."
    $COMPOSE_CMD build storefront
fi

# Start storefront
print_status "🛍️ Starting storefront..."
$COMPOSE_CMD up -d storefront

# Final status check
print_status "🔍 Checking final service status..."
$COMPOSE_CMD ps

# Display access information
echo ""
print_success "✅ Saleor All-in-One Platform is ready!"
echo ""
echo "🌐 Access URLs:"
echo "  📊 Dashboard (Admin):     https://dashboard.saleor.tattoogoat.com"
echo "  🛍️  Storefront (Store):   https://storefront.saleor.tattoogoat.com"
echo "  🔌 API (GraphQL):        https://api.saleor.tattoogoat.com"
echo "  📧 Mailpit (Email):      https://mailpit.saleor.tattoogoat.com"
echo "  🔍 Jaeger (Tracing):     http://localhost:16686"
echo "  ⚙️  NPM (Proxy Manager):  http://localhost:81"
echo ""
echo "🔑 Admin Credentials:"
echo "  Email:    web@tschenfeng.com"
echo "  Username: doge"
echo "  Password: doge.2010"
echo ""
echo "📝 Local Development URLs:"
echo "  Dashboard:  http://localhost:9000"
echo "  Storefront: http://localhost:3030"
echo "  API:        http://localhost:8000"
echo "  Mailpit:    http://localhost:8025"
echo ""
print_success "🎉 Setup complete! Your Saleor platform is ready to use."
