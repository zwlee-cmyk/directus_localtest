# Directus Local Workflow Testing Environment

A local Docker-based environment for testing Directus Flows (Workflows). This setup includes Directus, PostgreSQL, and Redis for a complete local development experience.

## 🚀 Quick Start

### Prerequisites

- [Docker](https://docs.docker.com/get-docker/) (v20.10+)
- [Docker Compose](https://docs.docker.com/compose/install/) (v2.0+)

### Start the Environment

```bash
# Option 1: Using the helper script
./scripts/start.sh

# Option 2: Using Docker Compose directly
docker compose up -d
```

### Access Directus

Once started, access the Directus Admin Panel:

- **URL**: http://localhost:8055
- **Email**: admin@example.com
- **Password**: admin123

## 📁 Project Structure

```
.
├── docker-compose.yml    # Docker services configuration
├── .env                  # Environment variables (create from .env.example)
├── .env.example          # Example environment configuration
├── uploads/              # File uploads storage
├── extensions/           # Directus extensions
├── snapshots/            # Schema snapshots
├── scripts/              # Helper scripts
│   ├── start.sh          # Start the environment
│   ├── stop.sh           # Stop the environment
│   ├── reset.sh          # Reset all data
│   ├── logs.sh           # View service logs
│   └── snapshot.sh       # Manage schema snapshots
└── docs/
    └── workflows/        # Workflow documentation & examples
```

## 🔧 Helper Scripts

| Script | Description |
|--------|-------------|
| `./scripts/start.sh` | Start all services and wait for readiness |
| `./scripts/stop.sh` | Stop all services |
| `./scripts/reset.sh` | Reset environment (deletes all data!) |
| `./scripts/logs.sh [service]` | View logs (default: directus) |
| `./scripts/snapshot.sh create [name]` | Create schema snapshot |
| `./scripts/snapshot.sh apply [name]` | Apply schema snapshot |

## 🔄 Testing Workflows (Flows)

### What are Directus Flows?

Flows are Directus's automation system that lets you create workflows triggered by events, schedules, or manual actions. They're perfect for:

- Automating data transformations
- Sending notifications
- Integrating with external services
- Complex business logic

### Creating Your First Flow

1. **Access Flows**: In the Directus Admin Panel, click **Settings** (gear icon) → **Flows**

2. **Create a New Flow**: Click the **+** button

3. **Configure a Trigger**: Choose from:
   - **Event Hook**: Triggered by CRUD operations
   - **Schedule**: Run on a cron schedule
   - **Manual**: Triggered via API or button
   - **Webhook**: Triggered by external HTTP requests

4. **Add Operations**: Chain operations like:
   - **Condition**: Branch based on logic
   - **Run Script**: Execute custom JavaScript
   - **Send Email**: Send notifications
   - **Send Notification**: In-app notifications
   - **Request URL**: Make HTTP requests
   - **Read Data / Create Data / Update Data / Delete Data**: Database operations
   - **Transform Payload**: Modify data
   - **Log to Console**: Debug logging

### Example: Item Created Notification Flow

Here's a simple flow that logs when an item is created:

1. **Trigger**: Event Hook
   - Scope: `items.create`
   - Collections: Select your collection

2. **Operation 1**: Log to Console
   - Message: `New item created: {{$trigger.payload}}`

3. **Operation 2**: Send Notification
   - Users: Select admin user
   - Subject: `New item created`
   - Message: `A new item was created in {{$trigger.collection}}`

### Example: Scheduled Data Sync Flow

1. **Trigger**: Schedule
   - Cron: `0 * * * *` (every hour)

2. **Operation 1**: Request URL
   - Method: GET
   - URL: `https://api.example.com/data`

3. **Operation 2**: Run Script
   ```javascript
   module.exports = async function(data) {
     // Transform the external API data
     const items = data.request_url.data;
     return { items: items.map(item => ({
       name: item.title,
       external_id: item.id
     }))};
   }
   ```

4. **Operation 3**: Create Data
   - Collection: `synced_items`
   - Payload: `{{$last.items}}`

### Testing Flows via API

You can trigger manual flows via the API:

```bash
# Trigger a manual flow
curl -X POST http://localhost:8055/flows/trigger/{flow-uuid} \
  -H "Authorization: Bearer YOUR_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"key": "value"}'
```

### Debugging Flows

1. **Enable Debug Logging**: Set `LOG_LEVEL=debug` in `.env`

2. **View Logs**:
   ```bash
   ./scripts/logs.sh directus
   ```

3. **Use Log Operations**: Add "Log to Console" operations in your flow

4. **Check Flow Runs**: In Directus Admin → Settings → Flows → Select Flow → "Logs" tab

## ⚙️ Configuration

### Environment Variables

Key environment variables in `.env`:

| Variable | Description | Default |
|----------|-------------|---------|
| `DIRECTUS_PORT` | Port for Directus | `8055` |
| `ADMIN_EMAIL` | Admin account email | `admin@example.com` |
| `ADMIN_PASSWORD` | Admin account password | `admin123` |
| `LOG_LEVEL` | Logging level | `info` |
| `FLOWS_EXEC_ALLOWED_MODULES` | Node modules allowed in Run Script | `lodash,moment,axios` |

### Allowing Node Modules in Flows

To use additional Node.js modules in "Run Script" operations:

```env
# In .env file
FLOWS_EXEC_ALLOWED_MODULES=array-join,lodash,moment,axios,node-fetch,uuid
```

### Exposing Environment Variables to Flows

```env
# In .env file
FLOWS_ENV_ALLOW_LIST=API_KEY,WEBHOOK_SECRET
API_KEY=your-api-key
WEBHOOK_SECRET=your-secret
```

Then in your flow script:
```javascript
const apiKey = process.env.API_KEY;
```

## 🔒 Security Notes

This setup is for **local development only**. For production:

- Generate new `KEY` and `SECRET` values
- Use strong admin passwords
- Enable rate limiting
- Configure proper CORS settings
- Use HTTPS
- Review and restrict `FLOWS_EXEC_ALLOWED_MODULES`

## 📚 Resources

- [Directus Flows Documentation](https://docs.directus.io/app/flows.html)
- [Directus API Reference](https://docs.directus.io/reference/introduction.html)
- [Directus Self-Hosting Guide](https://docs.directus.io/self-hosted/quickstart.html)
- [Docker Configuration](https://docs.directus.io/self-hosted/config-options.html)

## 🛠️ Troubleshooting

### Directus won't start

```bash
# Check logs
./scripts/logs.sh directus

# Check all services
docker compose ps

# Restart services
docker compose restart
```

### Database connection issues

```bash
# Check database logs
./scripts/logs.sh database

# Verify database is healthy
docker compose exec database pg_isready
```

### Reset everything

```bash
# Warning: This deletes all data!
./scripts/reset.sh
```

### Port already in use

Change the port in `.env`:
```env
DIRECTUS_PORT=8056
```

## 📝 License

This local environment setup is provided as-is for development purposes.
