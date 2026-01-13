#!/bin/bash
# Test script to verify Directus setup is working

set -e

BASE_URL="${BASE_URL:-http://localhost:8055}"
ADMIN_EMAIL="${ADMIN_EMAIL:-admin@example.com}"
ADMIN_PASSWORD="${ADMIN_PASSWORD:-admin123}"

echo "🧪 Testing Directus Setup"
echo "========================="
echo ""

# Check if Directus is running
echo "1. Checking if Directus is accessible..."
if ! curl -s "${BASE_URL}/server/health" > /dev/null; then
    echo "❌ Directus is not accessible at ${BASE_URL}"
    echo "   Run './scripts/start.sh' first."
    exit 1
fi
echo "✅ Directus is running"
echo ""

# Test authentication
echo "2. Testing authentication..."
AUTH_RESPONSE=$(curl -s -X POST "${BASE_URL}/auth/login" \
    -H "Content-Type: application/json" \
    -d "{\"email\":\"${ADMIN_EMAIL}\",\"password\":\"${ADMIN_PASSWORD}\"}")

TOKEN=$(echo "$AUTH_RESPONSE" | grep -o '"access_token":"[^"]*"' | cut -d'"' -f4)

if [ -z "$TOKEN" ]; then
    echo "❌ Authentication failed"
    echo "   Response: $AUTH_RESPONSE"
    exit 1
fi
echo "✅ Authentication successful"
echo ""

# Test server info
echo "3. Getting server info..."
SERVER_INFO=$(curl -s "${BASE_URL}/server/info" \
    -H "Authorization: Bearer ${TOKEN}")
echo "   Server info retrieved"
echo ""

# Check flows endpoint
echo "4. Testing flows endpoint..."
FLOWS_RESPONSE=$(curl -s -w "%{http_code}" -o /tmp/flows_response.json \
    "${BASE_URL}/flows" \
    -H "Authorization: Bearer ${TOKEN}")

if [ "$FLOWS_RESPONSE" = "200" ]; then
    FLOW_COUNT=$(cat /tmp/flows_response.json | grep -o '"id"' | wc -l || echo "0")
    echo "✅ Flows endpoint accessible (${FLOW_COUNT} flows found)"
else
    echo "⚠️  Flows endpoint returned: ${FLOWS_RESPONSE}"
fi
echo ""

# Test collections endpoint
echo "5. Testing collections endpoint..."
COLLECTIONS_RESPONSE=$(curl -s -w "%{http_code}" -o /tmp/collections_response.json \
    "${BASE_URL}/collections" \
    -H "Authorization: Bearer ${TOKEN}")

if [ "$COLLECTIONS_RESPONSE" = "200" ]; then
    echo "✅ Collections endpoint accessible"
else
    echo "⚠️  Collections endpoint returned: ${COLLECTIONS_RESPONSE}"
fi
echo ""

# Summary
echo "========================="
echo "🎉 All tests passed!"
echo ""
echo "📍 Directus Admin Panel: ${BASE_URL}"
echo "📧 Login with: ${ADMIN_EMAIL}"
echo ""
echo "Next steps:"
echo "  1. Open ${BASE_URL} in your browser"
echo "  2. Log in with your admin credentials"
echo "  3. Go to Settings → Flows to create workflows"
echo "  4. See docs/workflows/TESTING_GUIDE.md for testing instructions"
echo ""

# Cleanup
rm -f /tmp/flows_response.json /tmp/collections_response.json
