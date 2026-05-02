#!/bin/bash
# dwm non-blocking autostart script
# This script runs in the background during dwm startup

feh --no-fehbg --bg-fill https://picsum.photos/1920/1080 2>/dev/null || true
pgrep -x picom > /dev/null || picom --config ~/.config/picom/picom.conf -b &
pgrep -x fcitx5 > /dev/null || fcitx5 -d &
pgrep -x clash-verge >/dev/null || (clash-verge &)
