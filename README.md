# SAMS

## Run with Docker

Create `.env` from `.env.example` if you do not already have one. Update the
example passwords, then start the services from the repository root:

```powershell
if (-not (Test-Path .env)) { Copy-Item .env.example .env }
docker compose up --build
```

The backend is available at `http://localhost:8080`. It connects to PostgreSQL
and Redis on the private Compose network using the `postgres` and `redis`
service names. Their data persists in Docker volumes.