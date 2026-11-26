#!/usr/bin/env bash
set -uo pipefail

LIST=$(nmcli --terse --fields "SIGNAL,SECURITY,SSID" dev wifi list | \
    sort -t: -k1 -nr | \
    awk -F: '
    {
        sig = $1
        sec = $2
        ssid = $3
        for (i = 4; i <= NF; i++) ssid = ssid ":" $i
        gsub(/\\:/, ":", ssid)
        if (ssid == "" || seen[ssid]++) next
        icon = (sec == "--" || sec == "") ? "🔓" : "🔒"
        printf "%s %s (%s%%)\n", icon, ssid, sig
    }
')

[ -z "$LIST" ] && exit 0

CHOSEN_LINE=$(printf "%s\n" "$LIST" | wofi --dmenu --cache-file /dev/null --prompt "Select Wi-Fi" --width 450 --height 400)
[ -z "$CHOSEN_LINE" ] && exit 0

CHOSEN_NETWORK=$(printf "%s" "$CHOSEN_LINE" | sed -E 's/^[^ ]+ +//; s/ \([0-9]+%\)$//')
[ -z "$CHOSEN_NETWORK" ] && exit 0

# 1. Try saved profile or open network directly
if nmcli device wifi connect "$CHOSEN_NETWORK" >/dev/null 2>&1; then
    exit 0
fi

# 2. Ask for passphrase in Wofi (--cache-file /dev/null avoids caching password/prompt)
HINT="Enter Wi-Fi passphrase for $CHOSEN_NETWORK"
PASS=$(printf "%s\n" "$HINT" | wofi --dmenu --password --cache-file /dev/null --prompt "Passphrase" --width 450 --height 120)
[ -z "$PASS" ] || [ "$PASS" = "$HINT" ] && exit 0

# 3. Replace any stale profile with psk-flags 0 (stored securely in NM system-connections)
nmcli connection delete id "$CHOSEN_NETWORK" >/dev/null 2>&1 || true
nmcli connection add type wifi ifname "*" con-name "$CHOSEN_NETWORK" ssid "$CHOSEN_NETWORK" \
    wifi-sec.key-mgmt wpa-psk wifi-sec.psk-flags 0 >/dev/null 2>&1

if ! nmcli --ask device wifi connect "$CHOSEN_NETWORK" >/dev/null 2>&1 <<EOF
$PASS
EOF
then
    nmcli connection delete id "$CHOSEN_NETWORK" >/dev/null 2>&1 || true
    command -v notify-send >/dev/null 2>&1 && notify-send -u normal "Wi-Fi" "Failed to connect to $CHOSEN_NETWORK"
    exit 1
fi
