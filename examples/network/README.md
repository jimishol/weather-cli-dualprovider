# Network (Waybar + Wofi + Polkit)

Lightweight Waybar `network` module with a Wofi Wi-Fi menu script and a Polkit rule for passwordless NetworkManager actions without a persistent secret agent.

## Files

- `wifi-menu.sh` — Scans Wi-Fi networks sorted by signal strength, connects directly to saved or open networks, prompts for passphrases via Wofi only for new networks, and saves credentials in NetworkManager (`psk-flags 0`).

## Dependencies

- **Required:** `waybar`, `wofi`, `networkmanager` (`nmcli`), `polkit`
- **Middle-click IP action:** `curl`, `libnotify` (`notify-send`), `wl-clipboard` (`wl-copy`)
- **Optional:** `libnotify` (`notify-send`) for failure notifications in `wifi-menu.sh`
- **Fonts:** A Nerd Font (or Font Awesome / Material Design Icons) for the Waybar glyphs.

> `wifi-menu.sh` targets `wofi --dmenu` and requires flag changes for `rofi`.

## Setup

### 1. Polkit Rule

Save to `/etc/polkit-1/rules.d/50-nm-wifi.rules` (`root:root`, `0644`), replacing `YOUR_USERNAME`:

```javascript
polkit.addRule(function(action, subject) {
    if (action.id.indexOf("org.freedesktop.NetworkManager.") === 0 &&
        subject.user === "YOUR_USERNAME" &&
        subject.active) {
        return polkit.Result.YES;
    }
});

```

Lexical ordering (`50-` before `90-default-privs.rules` on distros such as openSUSE Tumbleweed) ensures this rule takes priority.

### 2. Wi-Fi Script

```bash
mkdir -p ~/.config/waybar/scripts
cp wifi-menu.sh ~/.config/waybar/scripts/wifi-menu.sh
chmod +x ~/.config/waybar/scripts/wifi-menu.sh

```

### 3. Waybar Module

Add to `~/.config/waybar/config.jsonc` and reload Waybar (`pkill -SIGUSR2 waybar`):

```jsonc
  "network": {
      "interval": 5,
      "format-wifi": "",
      "format-ethernet": "",
      "format-linked": "  Connecting...",
      "format-disconnected": "⚠",
      "format-disabled": "󰖪",
      "tooltip-format-wifi": "{essid} ({signalStrength}%)\n{ifname}   {ipaddr}\n {bandwidthDownBits}   {bandwidthUpBits}",
      "tooltip-format-ethernet": "{ifname}   {ipaddr}\n {bandwidthDownBits}   {bandwidthUpBits}",
      "tooltip-format-disconnected": "Disconnected",
      "tooltip-format-disabled": "Wi-Fi disabled (rfkill)",
      "on-click-right": "$HOME/.config/waybar/scripts/wifi-menu.sh",
      "on-click-middle": "IP=$(curl -fs checkip.dynu.com | sed 's/.*: //') && { notify-send -u low 'Public IP' \"$IP\"; printf '%s' \"$IP\" | wl-copy; }"
    },
```

## How It Works

* **Saved and open networks first:** Runs `nmcli device wifi connect` immediately so known profiles and open networks connect without prompting.
* **On-demand passphrase prompt:** For unknown networks, Wofi opens in `--password` mode with `--cache-file /dev/null` to prompt for the passphrase without writing prompts or inputs to Wofi's cache.
* **Persistent profile storage:** Creates new profiles with `wifi-sec.psk-flags 0` so NetworkManager stores secrets in system profiles instead of relying on a background agent, removing failed profiles on error.
* **Middle-click public IP:** Fetches the public IP once via `curl`, shows a `notify-send` alert, and copies the IP via `wl-copy`.
