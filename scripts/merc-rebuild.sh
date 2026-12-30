#!/usr/bin/env bash
# Convenience helper to rebuild the local host or deploy remotely over Tailscale.
# Usage:
#   ./scripts/merc-rebuild.sh                  # rebuild current host
#   ./scripts/merc-rebuild.sh RPi rpi          # remote deploy RPi over Tailscale
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
HOST="${1:-$(hostname)}"
TARGET_ADDR="${2:-}"

if [[ -z "$TARGET_ADDR" ]]; then
  echo "==> Rebuilding local host: ${HOST}"
  if command -v nh >/dev/null 2>&1; then
    nh os switch "${REPO_DIR}" --hostname "${HOST}"
  else
    sudo nixos-rebuild switch --flake "${REPO_DIR}#${HOST}"
  fi
else
  echo "==> Deploying ${HOST} remotely to mercury@${TARGET_ADDR}..."
  nixos-rebuild switch \
    --flake "${REPO_DIR}#${HOST}" \
    --target-host "mercury@${TARGET_ADDR}" \
    --use-remote-sudo
fi
