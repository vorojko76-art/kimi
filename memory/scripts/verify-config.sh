#!/bin/bash
SETTINGS="/root/.claude/settings.json"
ERRORS=""

if ! jq empty "$SETTINGS" 2>/dev/null; then
    ERRORS="settings.json: invalid JSON"
fi

if [ -z "$ERRORS" ]; then
    while IFS= read -r cmd; do
        path=$(echo "$cmd" | grep -oE '/[^ ]+\.sh' | head -1)
        if [ -n "$path" ] && [ ! -f "$path" ]; then
            ERRORS="${ERRORS}Missing hook script: $path\n"
        fi
    done < <(jq -r '.. | strings | select(startswith("bash ") or startswith("sh "))' "$SETTINGS" 2>/dev/null)
fi

if [ -n "$ERRORS" ]; then
    printf '{"systemMessage": "⚠️ Claude config issue:\\n%s"}' "$ERRORS"
fi
