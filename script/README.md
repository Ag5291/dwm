# DWM Autostart Scripts

This directory contains autostart scripts for dwm.

## Installation

Copy these scripts to your XDG data directory:

```bash
# Option 1: Using XDG_DATA_HOME (recommended)
mkdir -p "$XDG_DATA_HOME/dwm"
cp autostart*.sh "$XDG_DATA_HOME/dwm/"

# Option 2: Using ~/.local/share (default)
mkdir -p ~/.local/share/dwm
cp autostart*.sh ~/.local/share/dwm/
```

## Scripts

### autostart_blocking.sh
- Runs during dwm startup and blocks until completion
- Use for initialization tasks that must complete before dwm starts
- Examples: wallpaper setting, initial configuration

### autostart.sh
- Runs in the background during dwm startup
- Use for long-running daemon applications
- Examples: status bar, notification daemon, network manager

## Usage Notes

- Both scripts must be executable: `chmod +x autostart*.sh`
- Scripts run with `bash`, so make sure bash syntax is used
- Place these in either:
  - `$XDG_DATA_HOME/dwm/` (if XDG_DATA_HOME is set)
  - `~/.local/share/dwm/` (default location)
  - `~/.dwm/` (fallback if above don't exist)
