#!/bin/bash
# dwm blocking autostart script
# This script runs during dwm startup and blocks until completion
# Place long-running initialization tasks here

feh --no-fehbg --bg-fill https://picsum.photos/1920/1080 2>/dev/null || true
pgrep -x picom > /dev/null || picom --config ~/.config/picom/picom.conf -b &
pgrep -x fcitx5 > /dev/null || fcitx5 -d &
