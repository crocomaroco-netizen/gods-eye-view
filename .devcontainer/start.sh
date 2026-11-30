#!/usr/bin/env bash
# Starts God's Eye View in the Codespace and makes port 4173 public (no login needed).
cd "$(dirname "$0")/.."
LOG=/tmp/gev.log
export GEV_ALLOWED_HOSTS="$CODESPACE_NAME-4173.$GITHUB_CODESPACES_PORT_FORWARDING_DOMAIN"
[ -d node_modules ] || npm ci >> "$LOG" 2>&1
if ! curl -s -o /dev/null http://localhost:4173; then
  setsid nohup npm run dev >> "$LOG" 2>&1 < /dev/null &
fi
for i in $(seq 1 90); do curl -s -o /dev/null http://localhost:4173 && break; sleep 5; done
for i in $(seq 1 30); do
  gh codespace ports visibility 4173:public -c "$CODESPACE_NAME" >> "$LOG" 2>&1 && echo "PORT PUBLIC" >> "$LOG" && break
  sleep 10
done
