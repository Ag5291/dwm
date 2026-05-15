#### autostart.sh
#- Runs in the background during dwm startup
#- Use for long-running daemon applications
#- Examples: status bar, notification daemon, network manager

feh --bg-scale https://bing.img.run/rand.php

pgrep -x "picom" > /dev/null || picom -b --config ~/.config/picom/picom.conf &
pgrep -x "fcitx5" > /dev/null || fcitx5 -d &

bash /home/liushijie/workspace/dwm/script/statusbar.sh &
