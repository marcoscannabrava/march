#!/usr/bin/env bash
set -u

# Skip bell if an explicit Antigravity hook notification just fired (avoids duplicates).
stamp_file="${XDG_RUNTIME_DIR:-/tmp}/agy-last-notify"
if [[ -f "$stamp_file" ]]; then
  last=$(cat "$stamp_file" 2>/dev/null || echo 0)
  now=$(date +%s)
  if (( now - last <= 3 )); then
    exit 0
  fi
fi

has_agy=false
has_codex=false
pgrep -x agy >/dev/null 2>&1 && has_agy=true
pgrep -x codex >/dev/null 2>&1 && has_codex=true

if [[ "$has_agy" == true && "$has_codex" == false ]]; then
  app="Antigravity"
  title="🔔 Antigravity"
  body="Antigravity needs your input"
elif [[ "$has_codex" == true && "$has_agy" == false ]]; then
  app="Codex"
  title="Codex needs your input"
  body="Open the terminal to continue."
else
  app="Terminal"
  title="🔔 Agent needs your input"
  body="Open the terminal to continue."
fi

sound="/usr/share/sounds/freedesktop/stereo/message-new-instant.oga"

notify-send \
  --urgency=normal \
  --app-name="$app" \
  --icon=dialog-information \
  "$title" \
  "$body" >/dev/null 2>&1 || true

if [[ -f "$sound" ]]; then
  if command -v paplay >/dev/null 2>&1; then
    paplay "$sound" >/dev/null 2>&1 || true
  elif command -v pw-play >/dev/null 2>&1; then
    pw-play "$sound" >/dev/null 2>&1 || true
  elif command -v canberra-gtk-play >/dev/null 2>&1; then
    canberra-gtk-play --file="$sound" --description="$title" >/dev/null 2>&1 || true
  fi
fi
