#!/bin/bash

# Antigravity CLI passes session JSON on stdin.
input=$(cat)

IFS=$'\t' read -r model used mode cwd branch < <(jq -r '[
    .model.display_name // "?",
    (.context_window.used_percentage // 0 | floor),
    (.cycle_mode | if . == null or . == "" then "-" else . end),
    .workspace.current_dir // .cwd // ".",
    .vcs.branch // ""
] | @tsv' <<< "$input")

# Fall back to git if vcs.branch wasn't provided.
if [ -z "$branch" ]; then
    branch=$(git -C "$cwd" --no-optional-locks branch --show-current 2>/dev/null)
fi
[ -n "$branch" ] && branch=" ($branch)"

mode_prefix=""
[ "$mode" != "-" ] && mode_prefix="[$mode] · "

printf '%s%s · %s%% ctx · %s%s' "$mode_prefix" "$model" "$used" "${cwd/#$HOME/\~}" "$branch"
