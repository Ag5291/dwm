#!/bin/bash
# dwm non-blocking autostart script
# This script runs in the background during dwm startup

# Start status bar/panel
dwmblocks &

# Start notification daemon
dunst &

# Start network manager applet
nm-applet &

# Start volume control daemon
volumeicon &

# Start clipboard manager
clipmenud &

# Other background applications
# pulseaudio &
# xfce4-power-manager &
# redshift -l 39.9:116.4 &
