#!/usr/bin/env zsh
set -euo pipefail

REPO_ROOT="${0:A:h:h}"
SRC="${REPO_ROOT}/plugins/openspec-workflow"
DEST="${HOME}/.gemini/config/plugins/openspec-workflow"

mkdir -p "${DEST}"

if [[ "${1:-}" == "--clean" ]]; then
  rsync -a --delete "${SRC}/" "${DEST}/"
else
  rsync -a "${SRC}/" "${DEST}/"
fi

echo "Installed openspec-workflow plugin to ${DEST}"
