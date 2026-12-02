#!/usr/bin/env bash
set -u

input=$(cat)

event=$(jq -r '.hookEventName // ""' <<<"$input" 2>/dev/null)
cwd=$(jq -r '.cwd // ""' <<<"$input" 2>/dev/null)
reason=$(jq -r '.terminationReason // ""' <<<"$input" 2>/dev/null)

project=$(basename "${cwd:-$PWD}")

notify_async() {
  local title="$1"
  local body="$2"
  local sound="$3"
  local stamp_file="${XDG_RUNTIME_DIR:-/tmp}/agy-last-notify"

  date +%s >"$stamp_file" 2>/dev/null || true

  (
    notify-send \
      --urgency=normal \
      --app-name=Antigravity \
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
  ) </dev/null >/dev/null 2>&1 &
}

case "$event" in
  PreToolUse)
    notify_async \
      "🔔 Antigravity" \
      "$project — Antigravity needs your input" \
      "/usr/share/sounds/freedesktop/stereo/message-new-instant.oga"
    printf '{"decision":"allow"}\n'
    ;;
  Stop)
    if [[ "$reason" != "USER_CANCELED" ]]; then
      if [[ "$reason" == "ERROR" ]]; then
        notify_async \
          "❌ Antigravity" \
          "$project — Antigravity stopped with an error" \
          "/usr/share/sounds/freedesktop/stereo/message-new-instant.oga"
      else
        notify_async \
          "✅ Antigravity" \
          "$project — Antigravity completed your task!" \
          "/usr/share/sounds/freedesktop/stereo/complete.oga"
      fi
    fi
    printf '{"decision":"stop"}\n'
    ;;
  *)
    printf '{}\n'
    ;;
esac
