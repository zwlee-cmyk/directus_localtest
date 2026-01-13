# Example Flows

This directory contains example flow configurations for common use cases.

## Available Examples

### 1. [Item Created Logger](./item-created-logger.json)
Simple flow that logs when items are created in any collection.

### 2. [Webhook Echo](./webhook-echo.json)
Webhook endpoint that echoes back the received payload.

### 3. [Scheduled Cleanup](./scheduled-cleanup.json)
Cron job that cleans up old/stale data.

### 4. [Data Sync Pipeline](./data-sync-pipeline.json)
Fetches data from an external API and syncs it locally.

### 5. [Approval Workflow](./approval-workflow.json)
Multi-step approval process with notifications.

## Importing Examples

### Via API

```bash
# Get auth token
TOKEN=$(curl -s -X POST http://localhost:8055/auth/login \
  -H "Content-Type: application/json" \
  -d '{"email":"admin@example.com","password":"admin123"}' \
  | jq -r '.data.access_token')

# Import a flow
curl -X POST http://localhost:8055/flows \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d @item-created-logger.json
```

### Via Admin UI

1. Go to Settings → Flows
2. Click the + button
3. Manually configure based on the JSON examples

## Creating Your Own

1. Design your flow in the Directus Admin UI
2. Export via API:
   ```bash
   curl http://localhost:8055/flows/{flow-id} \
     -H "Authorization: Bearer $TOKEN" | jq > my-flow.json
   ```
3. Add to this directory for version control
