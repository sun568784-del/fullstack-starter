#!/usr/bin/env bash
set -euo pipefail

commit="${1:-HEAD}"
: "${DEPLOY_HOST:?Set DEPLOY_HOST}"
: "${DEPLOY_USER:?Set DEPLOY_USER}"
: "${DEPLOY_PATH:?Set DEPLOY_PATH}"
: "${DEPLOY_SSH_KEY:?Set DEPLOY_SSH_KEY to an SSH private-key value}"
deploy_port="${DEPLOY_PORT:-22}"

commit="$(git rev-parse --verify "${commit}^{commit}")"
key_file="$(mktemp)"
trap 'rm -f "$key_file"' EXIT
printf '%s\n' "$DEPLOY_SSH_KEY" > "$key_file"
chmod 600 "$key_file"

ssh=(ssh -i "$key_file" -p "$deploy_port" -o StrictHostKeyChecking=accept-new)
"${ssh[@]}" "${DEPLOY_USER}@${DEPLOY_HOST}" \
  "DEPLOY_PATH=$(printf '%q' "$DEPLOY_PATH") bash $(printf '%q' "$DEPLOY_PATH/scripts/remote-deploy.sh") $(printf '%q' "$commit")"
