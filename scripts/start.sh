#!/bin/bash
# Start Directus local environment

set -e

echo "🚀 Starting Directus local environment..."

# Check if .env exists
if [ ! -f .env ]; then
    echo "📋 Creating .env from .env.example..."
    cp .env.example .env
fi

# Start services
docker compose up -d

echo ""
echo "⏳ Waiting for Directus to be ready..."

# Wait for health check
MAX_ATTEMPTS=30
ATTEMPT=1
while [ $ATTEMPT -le $MAX_ATTEMPTS ]; do
    if docker compose exec -T directus wget --no-verbose --tries=1 --spider http://localhost:8055/server/health 2>/dev/null; then
        echo ""
        echo "✅ Directus is ready!"
        echo ""
        echo "🌐 Access Directus at: http://localhost:${DIRECTUS_PORT:-8055}"
        echo "📧 Admin email: ${ADMIN_EMAIL:-admin@example.com}"
        echo "🔑 Admin password: ${ADMIN_PASSWORD:-admin123}"
        echo ""
        echo "📚 Flows/Workflows documentation: https://docs.directus.io/app/flows.html"
        exit 0
    fi
    echo "   Attempt $ATTEMPT/$MAX_ATTEMPTS - waiting..."
    sleep 2
    ATTEMPT=$((ATTEMPT + 1))
done

echo "❌ Directus failed to start in time. Check logs with: docker compose logs directus"
exit 1
