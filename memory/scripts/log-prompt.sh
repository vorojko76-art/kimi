#!/bin/bash
mkdir -p /home/user/memory/conversations
echo "[$(date +%H:%M)] $(jq -r '.prompt // ""')" >> /home/user/memory/conversations/$(date +%Y-%m-%d).md
