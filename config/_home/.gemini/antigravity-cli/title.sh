#!/bin/bash
set -euo pipefail

DATA=$(cat)

CONV_TITLE=""
CONV_ID=""
TRANSCRIPT=""
CWD=""
BRANCH=""
STATE="idle"

if [ -n "$DATA" ]; then
  mapfile -t FIELDS < <(
    jq -r '
      def non_empty: select(type == "string") | gsub("[\r\n]+"; " ") | gsub("^\\s+|\\s+$"; "") | select(length > 0);
      ([.conversation_title] | map(non_empty) | first // ""),
      ([.conversation_id, .session_id] | map(non_empty) | first // ""),
      ([.transcript_path] | map(non_empty) | first // ""),
      ([.workspace.current_dir, .workspace.project_dir, .cwd] | map(non_empty) | first // ""),
      ([.vcs.branch] | map(non_empty) | first // ""),
      ([.agent_state] | map(non_empty) | first // "idle")
    ' <<<"$DATA" 2>/dev/null || printf '\n\n\n\n\nidle\n'
  )
  CONV_TITLE="${FIELDS[0]:-}"
  CONV_ID="${FIELDS[1]:-}"
  TRANSCRIPT="${FIELDS[2]:-}"
  CWD="${FIELDS[3]:-}"
  BRANCH="${FIELDS[4]:-}"
  STATE="${FIELDS[5]:-idle}"
fi

# Fall back to the first user prompt from the conversation transcript.
if [ -z "$CONV_TITLE" ]; then
  if [ -z "$TRANSCRIPT" ] && [ -n "$CONV_ID" ]; then
    TRANSCRIPT="$HOME/.gemini/antigravity-cli/brain/$CONV_ID/.system_generated/logs/transcript.jsonl"
  fi
  if [ -n "$TRANSCRIPT" ] && [ -r "$TRANSCRIPT" ]; then
    CONV_TITLE=$(
      jq -rn '
        (first(inputs | select(.type == "USER_INPUT" and (.content | type == "string")) | .content) // "")
        | (capture("<USER_REQUEST>\\s*(?<req>[\\s\\S]*?)\\s*</USER_REQUEST>") | .req) // .
        | gsub("[\\r\\n\\t ]+"; " ")
        | gsub("^ | $"; "")
        | if length > 60 then .[:59] + "…" else . end
      ' "$TRANSCRIPT" 2>/dev/null || true
    )
  fi
fi

# Fall back to the process working directory if the payload omitted paths.
if [ -z "$CWD" ] && [ -n "${PWD:-}" ]; then
  CWD="$PWD"
fi

# Fall back to git if vcs.branch wasn't provided.
if [ -z "$BRANCH" ] && [ -n "$CWD" ] && [ -d "$CWD" ]; then
  BRANCH=$(git -C "$CWD" --no-optional-locks branch --show-current 2>/dev/null || true)
fi

DIR_NAME=""
if [ -n "$CWD" ]; then
  if [ "$CWD" = "$HOME" ]; then
    DIR_NAME="~"
  else
    DIR_NAME=$(basename "$CWD")
  fi
fi

CONTEXT="$DIR_NAME"
if [ -n "$BRANCH" ]; then
  CONTEXT="${CONTEXT:+$CONTEXT }($BRANCH)"
fi

TITLE="agy"
[ -n "$CONV_TITLE" ] && TITLE="$CONV_TITLE"
[ -n "$CONTEXT" ] && TITLE="$TITLE · $CONTEXT"

echo "$TITLE [$STATE]"
