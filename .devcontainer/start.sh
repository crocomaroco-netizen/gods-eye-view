#!/usr/bin/env bash
# Starts God's Eye View in the Codespace, tries to make port 4173 public,
# and pushes a short diagnostic report to the "status" branch.
cd "$(dirname "$0")/.."
LOG=/tmp/gev.log
: > "$LOG"
echo "node: $(node -v)  npm: $(npm -v)" >> "$LOG"
export GEV_ALLOWED_HOSTS="$CODESPACE_NAME-4173.$GITHUB_CODESPACES_PORT_FORWARDING_DOMAIN"
[ -d node_modules/vite ] || npm ci >> "$LOG" 2>&1
nohup npm run dev >> "$LOG" 2>&1 < /dev/null &
disown
CODE=000
for i in $(seq 1 60); do
  CODE=$(curl -s -o /dev/null -w '%{http_code}' http://localhost:4173/)
  [ "$CODE" != "000" ] && break
  sleep 5
done
VIS="not tried"
for i in $(seq 1 6); do
  if OUT=$(gh codespace ports visibility 4173:public -c "$CODESPACE_NAME" 2>&1); then VIS="ok"; break; else VIS="failed: $OUT"; fi
  sleep 10
done
S=/tmp/gev-status
rm -rf "$S" && mkdir -p "$S" && cd "$S"
{
  echo "updated: $(date -u +%FT%TZ)"
  echo "local_http: $CODE"
  echo "port_public: $VIS"
  echo "--- app log (tail) ---"; tail -n 60 "$LOG"
} > STATUS.txt
git init -q -b status
git -c user.name=codespace -c user.email=codespace@users.noreply.github.com add STATUS.txt
git -c user.name=codespace -c user.email=codespace@users.noreply.github.com commit -qm "status"
git push -qf "https://github.com/${GITHUB_REPOSITORY}.git" status:status > /tmp/gev-push.log 2>&1
