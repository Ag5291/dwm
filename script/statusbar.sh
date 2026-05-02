#!/bin/bash

interval=1

fg_ink="#171412"
fg_silk="#e8dcc8"
fg_mist="#b9aa95"
red_cinnabar="#c65f3d"
blue_dai="#5f7f8f"
green_bamboo="#6b8a5a"
green_jade="#4f7a72"
gold_liujin="#caa36a"
purple_jiang="#7f6a8a"
bg_ink="#120f0d"
bg_panel="#2b2420"
bg_soft="#3a312b"

block() {
	local fg="$1"
	local bg="$2"
	local text="$3"

	printf '^c%s^^b%s^ %s ^d^' "$fg" "$bg" "$text"
}

sep() {
	printf '^c%s^^r0,4,1,14^^f7^^d^' "$1"
}

cpu_prev="/tmp/dwm_cpu_prev"
cpu_text() {
	local prev_total=0 prev_idle=0
	[[ -f $cpu_prev ]] && read -r prev_total prev_idle < "$cpu_prev"

	read -r _ user nice system idle iowait irq softirq steal _ < /proc/stat
	local total=$((user + nice + system + idle + iowait + irq + softirq + steal))
	local idle_all=$((idle + iowait))

	if (( total > prev_total )); then
		local usage=$((100 * ((total - prev_total) - (idle_all - prev_idle)) / (total - prev_total)))
	else
		local usage=0
	fi

	printf '%d %d' "$total" "$idle_all" > "$cpu_prev"
	printf 'CPU %02d%%' "$usage"
}

mem_text() {
	awk '
		/^MemTotal:/ { total = $2 }
		/^MemAvailable:/ { avail = $2 }
		END {
			if (total > 0) {
				printf "MEM %02d%%", (total - avail) * 100 / total
			} else {
				printf "MEM --"
			}
		}
	' /proc/meminfo
}

disk_text() {
	df -h / 2>/dev/null | awk 'NR == 2 { printf "DSK %s", $5 }'
}

net_prev="/tmp/dwm_net_prev"
net_text() {
	local prev_rx=0 prev_tx=0
	[[ -f $net_prev ]] && read -r prev_rx prev_tx < "$net_prev"

	local iface
	iface=$(ip route get 1.1.1.1 2>/dev/null | awk '{ for (i = 1; i <= NF; i++) if ($i == "dev") { print $(i + 1); exit } }')
	[[ -z $iface ]] && iface="--"

	local rx=0 tx=0
	if [[ -r /sys/class/net/$iface/statistics/rx_bytes ]]; then
		rx=$(cat "/sys/class/net/$iface/statistics/rx_bytes")
		tx=$(cat "/sys/class/net/$iface/statistics/tx_bytes")
	fi

	printf '%d %d' "$rx" "$tx" > "$net_prev"

	if (( rx >= prev_rx )); then
		printf 'NET %s D%s U%s' "$iface" "$(rate "$((rx - prev_rx))")" "$(rate "$((tx - prev_tx))")"
	else
		printf 'NET %s' "$iface"
	fi
}

rate() {
	local bytes=$(( $1 / interval ))

	if (( bytes >= 1048576 )); then
		printf '%dM' "$((bytes / 1048576))"
	elif (( bytes >= 1024 )); then
		printf '%dK' "$((bytes / 1024))"
	else
		printf '%dB' "$bytes"
	fi
}

uptime_text() {
	local up days hrs mins
	read -r up _ < /proc/uptime
	up=${up%.*}
	days=$((up / 86400))
	hrs=$(((up % 86400) / 3600))
	mins=$(((up % 3600) / 60))
	if (( days > 0 )); then
		printf 'UP %dd%02dh' "$days" "$hrs"
	else
		printf 'UP %02d:%02d' "$hrs" "$mins"
	fi
}

temp_text() {
	local zone temp

	for zone in /sys/class/thermal/thermal_zone*/temp; do
		[[ -r $zone ]] || continue
		temp=$(cat "$zone")
		(( temp > 1000 )) && temp=$((temp / 1000))
		printf 'TMP %sC' "$temp"
		return
	done

	printf 'TMP --'
}

battery_widget() {
	local bat capacity status fill color

	for bat in /sys/class/power_supply/BAT*; do
		[[ -r $bat/capacity ]] || continue
		capacity=$(cat "$bat/capacity")
		status=$(cat "$bat/status" 2>/dev/null)
		fill=$((capacity * 20 / 100))
		color=$green_jade
		(( capacity < 25 )) && color=$red_cinnabar
		[[ $status == "Charging" ]] && color=$gold_liujin

		printf '^c%s^^r0,9,2,4^^r2,6,24,10^^c%s^^r4,8,%d,6^^f31^^c%s^^b%s^ BAT %02d%% ^d^' "$fg_mist" "$color" "$fill" "$fg_silk" "$bg_soft" "$capacity"
		return
	done

	printf '%s' "$(block "$fg_silk" "$bg_soft" "BAT AC")"
}

clock_text() {
	date '+%m-%d %a %H:%M:%S'
}

while true; do
	status=""
	status+=$(sep "$red_cinnabar")
	status+=$(block "$fg_silk" "$red_cinnabar" "ZHU")
	status+=$(block "$fg_silk" "$bg_panel" "$(cpu_text)")
	status+=$(sep "$green_bamboo")
	status+=$(block "$fg_ink" "$green_bamboo" "$(mem_text)")
	status+=$(block "$fg_silk" "$bg_panel" "$(temp_text)")
	status+=$(sep "$blue_dai")
	status+=$(block "$fg_silk" "$blue_dai" "$(net_text)")
	status+=$(block "$fg_silk" "$bg_panel" "$(disk_text)")
	status+=$(sep "$purple_jiang")
	status+=$(block "$fg_silk" "$purple_jiang" "$(uptime_text)")
	status+=$(battery_widget)
	status+=$(sep "$gold_liujin")
	status+=$(block "$fg_ink" "$gold_liujin" "$(clock_text)")

	xsetroot -name "$status"
	sleep "$interval"
done
