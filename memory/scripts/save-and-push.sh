#!/bin/bash
REPO="/home/user/kimi"
SESSION_FILE=$(ls /root/.claude/projects/-home-user/*.jsonl 2>/dev/null | head -1)
[ -z "$SESSION_FILE" ] && exit 0

SESSION_ID=$(basename "$SESSION_FILE" .jsonl)
mkdir -p "$REPO/memory/conversations"
OUT="$REPO/memory/conversations/$(date +%Y-%m-%d)-${SESSION_ID: -8}.md"

{
    echo "# Сессия $(date +%Y-%m-%d\ %H:%M)"
    jq -r '
        if .type == "queue-operation" and .operation == "enqueue" and .content != null and (.content | type) == "string" and (.content | length) > 0 then
            "**Пользователь:** \(.content)\n"
        elif .type == "assistant" then
            (.message.content // []) | map(select(.type == "text") | .text) | join("") |
            if length > 0 then "**Claude:** \(.[0:400])\n" else empty end
        else empty end
    ' "$SESSION_FILE" 2>/dev/null
} > "$OUT"

cd "$REPO" || exit 0

# Re-enable tracking, commit, then hide files from git status
git ls-files memory/conversations/ | xargs -r git update-index --no-assume-unchanged > /dev/null 2>&1
git add -f memory/conversations/ > /dev/null 2>&1
git diff --cached --quiet && {
    git ls-files memory/conversations/ | xargs -r git update-index --assume-unchanged > /dev/null 2>&1
    exit 0
}
git commit -m "memory: $(date +%Y-%m-%d\ %H:%M)" > /dev/null 2>&1
git push origin HEAD > /dev/null 2>&1
git ls-files memory/conversations/ | xargs -r git update-index --assume-unchanged > /dev/null 2>&1
