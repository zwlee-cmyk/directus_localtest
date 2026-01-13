#!/bin/bash
# Reset Directus local environment (removes all data)

set -e

echo "⚠️  WARNING: This will delete all data including:"
echo "   - Database (all collections, items, flows)"
echo "   - Uploaded files"
echo ""
read -p "Are you sure? (y/N): " -n 1 -r
echo ""

if [[ $REPLY =~ ^[Yy]$ ]]; then
    echo "🗑️  Stopping and removing containers..."
    docker compose down -v
    
    echo "🗑️  Cleaning uploads..."
    rm -rf uploads/*
    touch uploads/.gitkeep
    
    echo "✅ Environment reset complete."
    echo ""
    echo "Run './scripts/start.sh' to start fresh."
else
    echo "❌ Reset cancelled."
fi
