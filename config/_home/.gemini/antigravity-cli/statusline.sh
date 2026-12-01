#!/bin/bash

# Antigravity CLI passes session JSON on stdin.
input=$(cat)

IFS=$'\t' read -r model effort used cwd branch < <(jq -r '[
    .model.display_name // "?",
    .model.effort // "-",
    (.context_window.used_percentage // 0 | floor),
    .workspace.current_dir // .cwd // ".",
    .vcs.branch // ""
] | @tsv' <<< "$input")

# Fall back to git if vcs.branch wasn't provided.
if [ -z "$branch" ]; then
    branch=$(git -C "$cwd" --no-optional-locks branch --show-current 2>/dev/null)
fi
[ -n "$branch" ] && branch=" ($branch)"

printf '%s · %s · %s%% ctx · %s%s' "$model" "$effort" "$used" "${cwd/#$HOME/\~}" "$branch"
