#!/bin/bash
# Create or apply Directus schema snapshot

set -e

ACTION=${1:-create}
SNAPSHOT_NAME=${2:-snapshot}

case $ACTION in
    create)
        echo "📸 Creating schema snapshot..."
        docker compose exec directus npx directus schema snapshot "./snapshots/${SNAPSHOT_NAME}.yaml"
        echo "✅ Snapshot saved to: snapshots/${SNAPSHOT_NAME}.yaml"
        ;;
    apply)
        if [ ! -f "snapshots/${SNAPSHOT_NAME}.yaml" ]; then
            echo "❌ Snapshot file not found: snapshots/${SNAPSHOT_NAME}.yaml"
            exit 1
        fi
        echo "📥 Applying schema snapshot..."
        docker compose exec directus npx directus schema apply "./snapshots/${SNAPSHOT_NAME}.yaml"
        echo "✅ Snapshot applied successfully."
        ;;
    diff)
        echo "📊 Comparing current schema with snapshot..."
        docker compose exec directus npx directus schema diff "./snapshots/${SNAPSHOT_NAME}.yaml"
        ;;
    *)
        echo "Usage: $0 [create|apply|diff] [snapshot-name]"
        echo ""
        echo "Examples:"
        echo "  $0 create              # Create snapshot.yaml"
        echo "  $0 create my-snapshot  # Create my-snapshot.yaml"
        echo "  $0 apply my-snapshot   # Apply my-snapshot.yaml"
        echo "  $0 diff my-snapshot    # Compare with my-snapshot.yaml"
        ;;
esac
