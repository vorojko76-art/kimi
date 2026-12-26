#!/bin/bash
# Restore memory scripts and settings on new container
REPO_URL="https://github.com/vorojko76-art/kimi"
REPO="/home/user/kimi"
SCRIPTS_SRC="$REPO/memory/scripts"
SCRIPTS_DST="/home/user/memory"

# Clone repo if not present
if [ ! -d "$REPO/.git" ]; then
    git clone --depth 1 "$REPO_URL" "$REPO" 2>/dev/null
fi

# Restore scripts
mkdir -p "$SCRIPTS_DST"
cp "$SCRIPTS_SRC"/log-prompt.sh "$SCRIPTS_DST/"
cp "$SCRIPTS_SRC"/save-and-push.sh "$SCRIPTS_DST/"
cp "$SCRIPTS_SRC"/verify-config.sh "$SCRIPTS_DST/"
chmod +x "$SCRIPTS_DST"/*.sh

# Configure git identity
git -C "$REPO" config user.email "vorojko76@gmail.com"
git -C "$REPO" config user.name "Claude Memory Bot"

# Hide conversation files from git status (managed by save-and-push.sh)
git -C "$REPO" ls-files memory/conversations/ | xargs -r git -C "$REPO" update-index --assume-unchanged 2>/dev/null
