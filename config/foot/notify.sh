#!/usr/bin/env bash
# Desktop notification + sound, shared by foot's bell and agent hooks.
# Usage:
#   notify.sh                        # terminal bell (skipped if an explicit notify just fired)
#   notify.sh <title> <body> [app]   # explicit notification (records timestamp to suppress duplicate bell)

set -u

SOUND="/usr/share/sounds/freedesktop/stereo/message-new-instant.oga"
STAMP_FILE="${XDG_RUNTIME_DIR:-/tmp}/foot-last-notify"

if [[ $# -eq 0 ]]; then
  if [[ -f "$STAMP_FILE" ]]; then
    last=$(cat "$STAMP_FILE" 2>/dev/null || echo 0)
    now=$(date +%s)
    (( now - last <= 3 )) && exit 0
  fi

  title="🔔 Terminal"
  body="Needs your attention"
  app="Terminal"
else
  title="$1"
  body="${2:-}"
  app="${3:-Terminal}"
  date +%s >"$STAMP_FILE" 2>/dev/null || true
fi

notify-send \
  --urgency=normal \
  --app-name="$app" \
  "$title" \
  "$body" >/dev/null 2>&1 || true

if [[ -f "$SOUND" ]]; then
  if command -v paplay >/dev/null 2>&1; then
    paplay "$SOUND" >/dev/null 2>&1 || true
  elif command -v pw-play >/dev/null 2>&1; then
    pw-play "$SOUND" >/dev/null 2>&1 || true
  elif command -v canberra-gtk-play >/dev/null 2>&1; then
    canberra-gtk-play --file="$SOUND" --description="$title" >/dev/null 2>&1 || true
  fi
fi
