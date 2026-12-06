#!/bin/bash

CUR_DIR="$(dirname "$(readlink -f "$0")")"
PARENT_DIR="$(dirname "$CUR_DIR")"
source "$PARENT_DIR/utils.sh"

POLICY_DIR="/etc/opt/chrome/policies/managed"

if [ ! -e "$POLICY_DIR" ] && [ ! -L "$POLICY_DIR" ]; then
    log_yellow "Chrome managed policy already removed."
    exit 0
fi

if sudo rm -rf "$POLICY_DIR"; then
    log_green "Chrome managed policy removed."
else
    log_red "Failed to remove $POLICY_DIR."
    exit 1
fi

chrome_bin=""
if command -v google-chrome-stable > /dev/null 2>&1; then
    chrome_bin="google-chrome-stable"
elif command -v google-chrome > /dev/null 2>&1; then
    chrome_bin="google-chrome"
fi

if [ -n "$chrome_bin" ] && pgrep -x chrome > /dev/null 2>&1; then
    "$chrome_bin" --refresh-platform-policy --no-startup-window > /dev/null 2>&1 || true
    log_green "Refreshed Chrome policies."
fi
