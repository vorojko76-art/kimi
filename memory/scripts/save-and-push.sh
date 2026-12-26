#!/bin/bash
REPO="/home/user/kimi"
SESSION_FILE=$(ls /root/.claude/projects/-home-user/*.jsonl 2>/dev/null | head -1)

# Save full conversation from transcript
if [ -n "$SESSION_FILE" ]; then
    mkdir -p "$REPO/memory/conversations"
    OUT="$REPO/memory/conversations/$(date +%Y-%m-%d).md"
    {
        echo ""
        echo "## Сессия $(date +%H:%M)"
        jq -r '
            if .type == "queue-operation" and .operation == "enqueue" and .content != null and (.content | type) == "string" and (.content | length) > 0 then
                "**Пользователь:** \(.content)"
            elif .type == "assistant" then
                (.message.content // []) | map(select(.type == "text") | .text) | join("") |
                if length > 0 then "**Claude:** \(.[0:400])\n" else empty end
            else empty end
        ' "$SESSION_FILE" 2>/dev/null
    } >> "$OUT"
fi

# Commit and push
cd "$REPO" || exit 0
git add memory/ 2>/dev/null
git diff --cached --quiet && exit 0
git commit -m "memory: $(date +%Y-%m-%d\ %H:%M)" 2>/dev/null
git push origin HEAD 2>/dev/null
