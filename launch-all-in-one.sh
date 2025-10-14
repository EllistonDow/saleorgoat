#!/bin/bash

# Saleor All-in-One Platform Launcher
# Complete e-commerce solution with frontend, backend, and all services

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

# Function to print colored output
print_header() {
    echo -e "${PURPLE}================================${NC}"
    echo -e "${PURPLE}  🛍️  Saleor All-in-One Platform${NC}"
    echo -e "${PURPLE}================================${NC}"
}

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

print_step() {
    echo -e "${CYAN}[STEP]${NC} $1"
}

# Display header
print_header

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
    COMPOSE_CMD="docker compose -f docker-compose-all-in-one.yml"
else
    COMPOSE_CMD="docker-compose -f docker-compose-all-in-one.yml"
fi

print_status "Using: $COMPOSE_CMD"

# Check if storefront directory exists
if [ ! -d "./storefront" ]; then
    print_error "Storefront directory not found. Please run the setup first."
    exit 1
fi

# Stop and remove existing containers and volumes
print_step "🔥 Stopping existing containers and removing volumes..."
$COMPOSE_CMD down -v

# Start core services first
print_step "🚀 Starting core services (Database, Redis)..."
$COMPOSE_CMD up -d db redis

# Wait for database to be healthy
print_status "⏳ Waiting for database to be healthy..."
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

# Wait for Redis to be healthy
print_status "⏳ Waiting for Redis to be healthy..."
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

# Start supporting services
print_step "🔧 Starting supporting services (Jaeger, Mailpit, NPM)..."
$COMPOSE_CMD up -d jaeger mailpit nginx-proxy-manager

# Start API and Worker
print_step "⚙️ Starting API and Worker services..."
$COMPOSE_CMD up -d api worker

# Wait for API to be healthy
print_status "⏳ Waiting for API to be healthy..."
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

# Run database migrations
print_step "🔄 Running database migrations..."
$COMPOSE_CMD exec -T api python manage.py migrate

# Populate database with sample data
print_step "📦 Populating database with sample data..."
$COMPOSE_CMD exec -T api python manage.py populatedb

# Create superuser
print_step "👤 Creating superuser..."
$COMPOSE_CMD exec -T api python manage.py createsuperuser --noinput --email web@tschenfeng.com --username doge || true

# Start Dashboard
print_step "📊 Starting Dashboard (Admin Panel)..."
$COMPOSE_CMD up -d dashboard

# Build and start Storefront
print_step "🛍️ Building and starting Storefront..."
$COMPOSE_CMD build storefront
$COMPOSE_CMD up -d storefront

# Final status check
print_step "🔍 Checking final service status..."
$COMPOSE_CMD ps

# Display access information
echo ""
print_success "✅ Saleor All-in-One Platform is ready!"
echo ""
echo -e "${GREEN}🌐 Access URLs:${NC}"
echo "  📊 Dashboard (Admin):     https://dashboard.saleor.tattoogoat.com"
echo "  🛍️  Storefront (Store):   https://storefront.saleor.tattoogoat.com"
echo "  🔌 API (GraphQL):        https://api.saleor.tattoogoat.com"
echo "  📧 Mailpit (Email):      https://mailpit.saleor.tattoogoat.com"
echo "  🔍 Jaeger (Tracing):     http://localhost:16686"
echo "  ⚙️  NPM (Proxy Manager):  http://localhost:81"
echo ""
echo -e "${GREEN}🔑 Admin Credentials:${NC}"
echo "  Email:    web@tschenfeng.com"
echo "  Username: doge"
echo "  Password: doge.2010"
echo ""
echo -e "${GREEN}📝 Local Development URLs:${NC}"
echo "  Dashboard:  http://localhost:9000"
echo "  Storefront: http://localhost:3030"
echo "  API:        http://localhost:8000"
echo "  Mailpit:    http://localhost:8025"
echo ""
echo -e "${GREEN}📚 Useful Commands:${NC}"
echo "  View logs:     $COMPOSE_CMD logs -f [service_name]"
echo "  Restart:       $COMPOSE_CMD restart [service_name]"
echo "  Stop all:      $COMPOSE_CMD down"
echo "  Full cleanup:  $COMPOSE_CMD down -v"
echo ""
print_success "🎉 Setup complete! Your complete Saleor platform is ready to use."
