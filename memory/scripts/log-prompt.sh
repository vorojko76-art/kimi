#!/bin/bash
mkdir -p /home/user/kimi/memory/conversations
echo "[$(date +%H:%M)] $(jq -r '.prompt // ""')" >> /home/user/kimi/memory/conversations/$(date +%Y-%m-%d).md
