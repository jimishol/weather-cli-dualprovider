# Weather CLI - Hyprlock Integration Example

This example demonstrates how to create a beautiful, dynamic lock screen using `hyprlock` that displays live weather data from `weather.sh`, a system clock, and current media status from `mpv`.

<p align="center">
  <img src="screenshot_hyprlock.png" alt="Hyprlock Weather and MPV Setup" width="500">
</p>

## Features
* **Live Weather:** Updates every 10 minutes using `weather.sh`.
* **Dynamic Media Status:** Displays "Now Playing" tracks via an active `mpv` instance.
* **Aesthetics:** Uses a blurred live screenshot as a background with crisp `JetBrains Mono` typography.

---

## Requirements & Dependencies

To make this setup work, you need the following tools installed on your system:

1. **Hyprlock:** The screen locker itself (`hyprlock`).
2. **JQ:** Used to parse the raw JSON data from the weather script (`jq`).
3. **Netcat:** Required by the MPV script to query the local socket (`openbsd-netcat` or equivalent with `-U` support).
4. **Font:** `JetBrains Mono` (ensure it is installed via your package manager).

---

## Installation & Configuration

### 1. Copy the Scripts
Move the provided scripts to your preferred scripts directory (e.g., `~/.config/hypr/scripts/`). 

### 2. Update Paths in `hyprlock.conf`
Open the provided `hyprlock.conf` and look for the **Weather** and **Now Playing** blocks. Update the paths to point to exactly where your scripts live:

```ini
# Weather Label
text = cmd[update:600000] /path/to/your/weather.sh | jq -r '.text'

# MPV Label
text = cmd[update:5000] /path/to/your/mpv-title.sh

```

### 3. Enable MPV IPC Sockets

The `mpv-title.sh` script relies on `mpv` communicating over a UNIX socket. You must add the following line to your `~/.config/mpv/mpv.conf`:

```ini
input-ipc-server=/tmp/mpv-socket

```

---

## Usage

Test your configuration by running:

```bash
hyprlock --config ./hyprlock.conf
```


## Troubleshooting

If `hyprlock` ever hangs or gets stuck and refuses to unlock, switch to another TTY (e.g., `Ctrl+Alt+F3`), log in, and run a recovery alias such as:

```zsh
# Intended to be run from another TTY when hyprlock hangs/crashes
alias unlock="pkill -9 hyprlock; hyprctl --instance 0 eval 'hl.clear_crashed_lockscreen()'; chvt 2 && exit"

```

***Note:** `hl.clear_crashed_lockscreen()` comes from a custom `hl` Hyprland plugin/Lua setup, `--instance 0` targets Hyprland instance `0`, and `chvt 2` assumes Hyprland is running on TTY2. Adjust the instance number and TTY to match your own setup (or switch TTYs manually with `Ctrl+Alt+Fn`).*
