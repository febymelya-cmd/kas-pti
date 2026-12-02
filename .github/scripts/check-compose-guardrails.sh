#!/usr/bin/env bash
# Guardrails Docker Compose untuk VPS Traefik multi-peserta.
set -euo pipefail

f="${1:-docker-compose.yml}"
fail=0

content="$(grep -vE '^[[:space:]]*#' "$f" | sed -E 's/[[:space:]]+#.*$//')"

reject() {
  local msg="$1" pattern="$2"
  if printf '%s\n' "$content" | grep -nE -- "$pattern"; then
    echo "ERROR: ${msg}"
    fail=1
  fi
}

reject "'ports:' tidak diizinkan (routing hanya via Traefik)" '^[[:space:]]*ports:'
reject "'container_name:' statis tidak diizinkan" '^[[:space:]]*container_name:'
reject "'privileged: true' tidak diizinkan" '^[[:space:]]*privileged:[[:space:]]*true'
reject "'network_mode: host' tidak diizinkan" '^[[:space:]]*network_mode:[[:space:]]*host'
reject "bind mount ke '/' tidak diizinkan" '-[[:space:]]*/:'
reject "bind mount '/var/run/docker.sock' tidak diizinkan" '/var/run/docker\.sock'

if [ "$fail" -ne 0 ]; then
  exit 1
fi

echo "Compose guardrails OK: ${f}"
