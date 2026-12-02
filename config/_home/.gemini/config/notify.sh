#!/usr/bin/env bash
set -u

input=$(cat)

event=$(jq -r '.hookEventName // ""' <<<"$input" 2>/dev/null)
cwd=$(jq -r '.cwd // ""' <<<"$input" 2>/dev/null)
reason=$(jq -r '.terminationReason // ""' <<<"$input" 2>/dev/null)

project=$(basename "${cwd:-$PWD}")

notify_async() {
  "$HOME/.config/foot/notify.sh" "$1" "$2" "Antigravity" </dev/null >/dev/null 2>&1 &
}

case "$event" in
  PreToolUse)
    notify_async \
      "🔔 Antigravity" \
      "$project — Antigravity needs your input"
    printf '{"decision":"allow"}\n'
    ;;
  Stop)
    if [[ "$reason" != "USER_CANCELED" ]]; then
      if [[ "$reason" == "ERROR" ]]; then
        notify_async \
          "❌ Antigravity" \
          "$project — Antigravity stopped with an error"
      else
        notify_async \
          "✅ Antigravity" \
          "$project — Antigravity completed your task!"
      fi
    fi
    printf '{"decision":"stop"}\n'
    ;;
  *)
    printf '{}\n'
    ;;
esac
