#!/usr/bin/env bash
set -euo pipefail

commit="${1:?Usage: rollback.sh <commit>}"
exec "$(dirname "$0")/deploy.sh" "$commit"
