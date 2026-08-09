#!/usr/bin/env bash
set -euo pipefail

commit="${1:?Usage: remote-deploy.sh <commit>}"
deploy_path="${DEPLOY_PATH:?Set DEPLOY_PATH}"
lock_file="/tmp/$(basename "$deploy_path").deploy.lock"

exec 9>"$lock_file"
flock -n 9 || { echo "Another deployment is running." >&2; exit 75; }

cd "$deploy_path"
test -f .env || { echo "Missing $deploy_path/.env; run bootstrap-server.sh first." >&2; exit 1; }
set -a
# Docker Compose and the health check must use the same application port.
source .env
set +a
previous_commit="$(git rev-parse HEAD)"

git fetch --quiet origin "$commit"
git cat-file -e "${commit}^{commit}"
git checkout --detach --quiet "$commit"

if ! docker compose up -d --build; then
  git checkout --detach --quiet "$previous_commit"
  docker compose up -d --build || true
  exit 1
fi

for _ in $(seq 1 30); do
  if curl --fail --silent --show-error "http://127.0.0.1:${APP_PORT:-8080}/api/health" >/dev/null; then
    echo "Deployment complete: $commit"
    exit 0
  fi
  sleep 2
done

echo "Health check failed; restoring $previous_commit" >&2
git checkout --detach --quiet "$previous_commit"
docker compose up -d --build
exit 1
