# Full-stack Starter

React + Vite frontend, Express API, PostgreSQL and Nginx in Docker Compose. Production traffic reaches only Nginx; the API and database remain on the private Compose network.

The images use DaoCloud's public Docker Hub mirror (`docker.m.daocloud.io`) so that pulls work more reliably from mainland China. Change the image prefixes back to Docker Hub if your server uses its own registry mirror.

## Local development

```bash
cp .env.example .env
# Set POSTGRES_PASSWORD in .env to a local-only value.
docker compose up --build
```

Open `http://localhost:8080`; the page calls `GET /api/health`. Stop the stack with `docker compose down`. Use `docker compose down -v` only when you intentionally want to delete the local database volume.

For separate frontend development, start the API/database stack with Compose, then run:

```bash
cd frontend
npm install
API_PORT=3000 npm run dev
```

Vite proxies `/api/*` to Express. API unit tests run with:

```bash
cd backend
npm install
npm test
```

## First server setup

1. Create a non-root `deploy` user with SSH key access, Docker and Docker Compose installed.
2. Give that user a deploy key (read-only is sufficient) for this Git repository.
3. SSH to the server and run:

```bash
DEPLOY_PATH=/opt/fullstack-starter ./scripts/bootstrap-server.sh git@github.com:OWNER/REPOSITORY.git
```

4. Edit `/opt/fullstack-starter/.env` and set a strong unique `POSTGRES_PASSWORD`. Keep this file only on the server.
5. Allow inbound TCP port `80` in the firewall. This initial version serves HTTP. Add a domain and TLS reverse proxy/certificate configuration before exposing sensitive production traffic.

## Deploy from your computer

Export deployment settings; do not save the private key in the repository:

```bash
export DEPLOY_HOST=server.example.com
export DEPLOY_USER=deploy
export DEPLOY_PATH=/opt/fullstack-starter
export DEPLOY_SSH_KEY="$(cat ~/.ssh/deploy_key)"
bash scripts/deploy.sh HEAD
```

The deploy script resolves the commit locally, SSHes to the server, builds that exact commit, and waits for `/api/health`. Deploy a prior commit to roll back application code:

```bash
bash scripts/rollback.sh <commit-sha>
```

Database migrations are intentionally not automated in this starter. Keep future migrations backward-compatible so an application rollback remains safe.

## Deploy from GitHub

The workflow runs on pushes to `main` and uses the same `scripts/deploy.sh` command. Add these repository secrets:

- `DEPLOY_HOST`
- `DEPLOY_PORT` (usually `22`)
- `DEPLOY_USER`
- `DEPLOY_PATH`
- `DEPLOY_SSH_KEY`

The server itself pulls source code, so it also needs the repository deploy key described above. GitHub never receives the application database password.
