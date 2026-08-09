#!/usr/bin/env bash
set -euo pipefail

repository_url="${1:-}"
deploy_path="${DEPLOY_PATH:-/opt/fullstack-starter}"

if [[ -z "$repository_url" ]]; then
  echo "Usage: $0 <git-repository-url>" >&2
  exit 64
fi

for command in docker git; do
  command -v "$command" >/dev/null || { echo "Missing required command: $command" >&2; exit 1; }
done
docker compose version >/dev/null

if [[ -e "$deploy_path" && ! -d "$deploy_path/.git" ]]; then
  echo "Deployment path exists and is not a Git repository: $deploy_path" >&2
  exit 1
fi

if [[ ! -d "$deploy_path/.git" ]]; then
  git clone "$repository_url" "$deploy_path"
fi

if [[ ! -f "$deploy_path/.env" ]]; then
  cp "$deploy_path/.env.example" "$deploy_path/.env"
  chmod 600 "$deploy_path/.env"
  echo "Created $deploy_path/.env. Set a strong POSTGRES_PASSWORD before deploying."
else
  echo "Kept existing $deploy_path/.env."
fi
