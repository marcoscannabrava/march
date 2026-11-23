#!/usr/bin/env bash
# Ping only when the session is done

input="$(cat)"

# Skip stops inside a subagent
[[ -n "$(jq -r '.agent_id // empty' <<<"$input")" ]] && exit 0

# Skip while agent work will wake us
busy="$(jq '[.background_tasks // [] | .[]
  | select(.type == "subagent" or .type == "workflow" or .type == "teammate")
  | select(.status == "running" or .status == "pending")] | length' <<<"$input")"
[[ "${busy:-0}" -gt 0 ]] && exit 0

notify-send "✅ Claude Code" "$(basename "$PWD"): Claude finished your task"
paplay /usr/share/sounds/freedesktop/stereo/complete.oga
