# Workflow Testing Guide

This guide covers comprehensive testing of Directus Flows/Workflows.

## Table of Contents

1. [Flow Types Overview](#flow-types-overview)
2. [Testing Triggers](#testing-triggers)
3. [Testing Operations](#testing-operations)
4. [API Testing](#api-testing)
5. [Debugging Techniques](#debugging-techniques)
6. [Common Test Scenarios](#common-test-scenarios)

---

## Flow Types Overview

### Trigger Types

| Trigger | Use Case | How to Test |
|---------|----------|-------------|
| **Event Hook** | React to CRUD operations | Create/update/delete items |
| **Schedule (Cron)** | Periodic tasks | Wait for schedule or use short interval |
| **Webhook** | External integrations | Send HTTP request to webhook URL |
| **Manual** | On-demand operations | API call or click button |
| **Another Flow** | Chain workflows | Trigger parent flow |

### Operation Types

| Operation | Purpose |
|-----------|---------|
| **Condition** | Branch logic based on conditions |
| **Run Script** | Execute custom JavaScript |
| **Request URL** | Make HTTP requests |
| **Send Email** | Send email notifications |
| **Send Notification** | In-app notifications |
| **Read Data** | Query database |
| **Create Data** | Insert records |
| **Update Data** | Modify records |
| **Delete Data** | Remove records |
| **Transform Payload** | Modify flow data |
| **Log to Console** | Debug logging |
| **Trigger Flow** | Chain to another flow |

---

## Testing Triggers

### 1. Event Hook Trigger

Test CRUD operations that trigger flows:

```bash
# Get auth token
TOKEN=$(curl -s -X POST http://localhost:8055/auth/login \
  -H "Content-Type: application/json" \
  -d '{"email":"admin@example.com","password":"admin123"}' \
  | jq -r '.data.access_token')

# Create an item (triggers items.create)
curl -X POST http://localhost:8055/items/your_collection \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"field1": "value1", "field2": "value2"}'

# Update an item (triggers items.update)
curl -X PATCH http://localhost:8055/items/your_collection/1 \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"field1": "updated_value"}'

# Delete an item (triggers items.delete)
curl -X DELETE http://localhost:8055/items/your_collection/1 \
  -H "Authorization: Bearer $TOKEN"
```

### 2. Schedule Trigger

For testing, use a short interval:
- `* * * * *` - Every minute
- `*/5 * * * *` - Every 5 minutes

Check execution:
```bash
./scripts/logs.sh directus | grep -i "flow"
```

### 3. Webhook Trigger

After creating a webhook flow, you'll get a URL like:
`http://localhost:8055/flows/trigger/{flow-uuid}`

Test with:
```bash
# GET request
curl http://localhost:8055/flows/trigger/{flow-uuid}

# POST with payload
curl -X POST http://localhost:8055/flows/trigger/{flow-uuid} \
  -H "Content-Type: application/json" \
  -d '{"data": "test payload"}'
```

### 4. Manual Trigger

```bash
# Via API
curl -X POST http://localhost:8055/flows/trigger/{flow-uuid} \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"custom_param": "value"}'
```

Or use the "Run Flow" button in the Directus Admin UI.

---

## Testing Operations

### Run Script Operation

Example script to test:

```javascript
module.exports = async function(data) {
  // Access trigger data
  const trigger = data.$trigger;
  
  // Access previous operation results
  const lastResult = data.$last;
  
  // Access specific operation by key
  const specificOp = data.operation_key;
  
  // Access environment variables (if allowed)
  const envVar = process.env.MY_VAR;
  
  // Return data for next operation
  return {
    processed: true,
    timestamp: new Date().toISOString(),
    input: trigger
  };
}
```

### Request URL Operation

Test external API calls:

```yaml
URL: https://httpbin.org/post
Method: POST
Headers:
  Content-Type: application/json
Body: |
  {
    "test": "{{$trigger.payload}}"
  }
```

### Condition Operation

Test branching logic:

```
Rule: {{$trigger.payload.status}} == 'approved'
```

---

## API Testing

### Authentication

```bash
# Login and get token
curl -X POST http://localhost:8055/auth/login \
  -H "Content-Type: application/json" \
  -d '{
    "email": "admin@example.com",
    "password": "admin123"
  }'
```

### List All Flows

```bash
curl http://localhost:8055/flows \
  -H "Authorization: Bearer $TOKEN"
```

### Get Flow Details

```bash
curl http://localhost:8055/flows/{flow-id} \
  -H "Authorization: Bearer $TOKEN"
```

### Get Flow Operations

```bash
curl http://localhost:8055/operations?filter[flow][_eq]={flow-id} \
  -H "Authorization: Bearer $TOKEN"
```

### Trigger Manual Flow

```bash
curl -X POST http://localhost:8055/flows/trigger/{flow-uuid} \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"key": "value"}'
```

---

## Debugging Techniques

### 1. Enable Debug Logging

In `.env`:
```env
LOG_LEVEL=debug
```

Restart Directus:
```bash
docker compose restart directus
```

### 2. Add Log Operations

Insert "Log to Console" operations at various points:
```
Message: DEBUG - Trigger data: {{$trigger}}
Message: DEBUG - After transform: {{$last}}
```

### 3. View Real-time Logs

```bash
./scripts/logs.sh directus
```

### 4. Check Flow Execution History

In Directus Admin:
1. Go to Settings → Flows
2. Select your flow
3. Click "Logs" tab
4. View execution history and errors

### 5. Use httpbin for Testing

Test outbound requests:
```
URL: https://httpbin.org/anything
```

This echoes back everything you send.

### 6. Local Webhook Testing

Use a tool like [webhook.site](https://webhook.site) or run locally:

```bash
# Simple Python server to catch webhooks
python3 -c "
from http.server import HTTPServer, BaseHTTPRequestHandler
import json

class Handler(BaseHTTPRequestHandler):
    def do_POST(self):
        content_length = int(self.headers['Content-Length'])
        body = self.rfile.read(content_length)
        print('Received:', json.dumps(json.loads(body), indent=2))
        self.send_response(200)
        self.end_headers()
        self.wfile.write(b'OK')

HTTPServer(('0.0.0.0', 9999), Handler).serve_forever()
"
```

---

## Common Test Scenarios

### Scenario 1: Data Validation Flow

**Goal**: Validate data before item creation

```
Trigger: Event Hook (items.create, filter: before)
↓
Operation 1: Condition
  Rule: {{$trigger.payload.email}} matches email regex
  ↓ (reject)
  Operation 2: Log to Console
    Message: Invalid email: {{$trigger.payload.email}}
  ↓
  Operation 3: Run Script
    // Throw to reject the operation
    throw new Error('Invalid email format');
```

### Scenario 2: External API Integration

**Goal**: Sync data from external API

```
Trigger: Schedule (0 */6 * * *)
↓
Operation 1: Request URL
  GET https://api.example.com/data
↓
Operation 2: Run Script
  // Transform external data
↓
Operation 3: Read Data
  Check if records exist
↓
Operation 4: Condition
  If exists → Update Data
  Else → Create Data
```

### Scenario 3: Notification System

**Goal**: Send notifications on specific events

```
Trigger: Event Hook (items.create, collection: orders)
↓
Operation 1: Read Data
  Get customer details
↓
Operation 2: Send Email
  To: {{read_data.customer.email}}
  Subject: Order Confirmation
↓
Operation 3: Send Notification
  To: Admin users
  Message: New order received
↓
Operation 4: Request URL
  POST to Slack webhook
```

### Scenario 4: Data Pipeline

**Goal**: Process and transform data

```
Trigger: Manual
↓
Operation 1: Read Data
  Get all unprocessed items
↓
Operation 2: Run Script
  // Batch processing logic
↓
Operation 3: Condition
  Loop through items
↓
Operation 4: Update Data
  Mark as processed
↓
Operation 5: Log to Console
  Summary of processed items
```

---

## Test Checklist

Use this checklist when testing flows:

- [ ] Flow triggers correctly
- [ ] All operations execute in order
- [ ] Conditions branch correctly
- [ ] Error handling works
- [ ] Data transforms correctly
- [ ] External API calls succeed
- [ ] Notifications are sent
- [ ] Database operations work
- [ ] Flow logs show in admin panel
- [ ] Performance is acceptable
- [ ] No memory leaks on repeated runs

---

## Next Steps

1. Review the [example flows](./examples/) directory
2. Check the [Directus Flows documentation](https://docs.directus.io/app/flows.html)
3. Join the [Directus Discord](https://directus.chat) for community support
