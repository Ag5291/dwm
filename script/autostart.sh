#!/bin/bash
# dwm non-blocking autostart script
# This script runs in the background during dwm startup

pgrep -x clash-verge >/dev/null || (clash-verge &)
