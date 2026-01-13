#!/bin/bash
# View Directus logs

SERVICE=${1:-directus}

echo "📋 Showing logs for: $SERVICE"
echo "   (Press Ctrl+C to exit)"
echo ""

docker compose logs -f "$SERVICE"
