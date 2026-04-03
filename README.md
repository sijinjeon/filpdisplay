# 🖥 FlipDisplay

**One-click switching between two Macs sharing a monitor.**

Mac Studio + Mac mini (or any two Macs) sharing a secondary monitor — switch inputs and disconnect/reconnect with a single click from the menu bar or a keyboard shortcut.

---

## Demo

```
Menu bar: 🖥 Primary  →  click  →  💻 Secondary
Menu bar: 💻 Secondary  →  click  →  🖥 Primary
```

Or use a single toggle hotkey via Raycast.

---

## How It Works

1. **Input switch** — Sends a DDC command to the shared monitor to change the input source (e.g. USB-C → HDMI)
2. **Disconnect** — Tells the primary Mac to stop rendering to that monitor (so your mouse won't drift into an empty screen)
3. **Reconnect** — On the way back, reconnects the monitor and switches the input back

---

## Requirements

| Tool | Purpose | Cost |
|---|---|---|
| [BetterDisplay](https://betterdisplay.pro) | Disconnect/reconnect display + DDC input switching | Free trial / $21.99 Pro |
| [SwiftBar](https://swiftbar.app) | Menu bar toggle | Free |
| [Raycast](https://raycast.com) | Hotkey toggle (optional) | Free |
| [displayplacer](https://github.com/jakehilborn/displayplacer) | Find monitor UUID | Free |

> ⚠️ BetterDisplay **Pro license** (or active trial) is required for the disconnect/reconnect feature.

---

## Install

```bash
git clone https://github.com/sijinjeon/flipdisplay.git
cd flipdisplay
chmod +x install.sh
./install.sh
```

The installer will:
- Check and install dependencies (Homebrew, displayplacer, SwiftBar)
- List your connected monitors and ask for the UUID of the shared monitor
- Ask for input source numbers (HDMI/USB-C/DisplayPort)
- Generate configured scripts and place them in `~/flipdisplay-plugins/`
- Print next steps for SwiftBar and Raycast setup

---

## Manual Setup

If you prefer to configure manually:

### 1. Find your monitor UUID

```bash
displayplacer list
```

Copy the `Persistent screen id` of the monitor you want to share.

### 2. Find input source numbers

Common DDC input values:

| Input | Value |
|---|---|
| DisplayPort 1 | 15 |
| DisplayPort 2 | 16 |
| HDMI 1 | 17 |
| HDMI 2 | 18 |
| USB-C / TB | 27 |

### 3. Edit scripts

Replace the following in `display-switch.1s.sh` and `toggle-display.sh`:

```bash
UUID="${FLIPDISPLAY_UUID}"                        # → your monitor UUID
value="${FLIPDISPLAY_INPUT_SECONDARY:-17}"        # → secondary Mac input number
value="${FLIPDISPLAY_INPUT_PRIMARY:-27}"          # → primary Mac input number
```

### 4. Set up SwiftBar

- Open SwiftBar → set plugin folder to `~/flipdisplay-plugins/`
- The 🖥 icon will appear in your menu bar

### 5. Set up Raycast (optional)

- Raycast Settings → Extensions → Scripts → Add Directories → `~/flipdisplay-plugins/`
- Search "Display 전환" → assign a hotkey

---

## File Structure

```
flipdisplay/
├── README.md
├── install.sh              ← automated installer
├── display-switch.1s.sh    ← SwiftBar menu bar plugin
└── toggle-display.sh       ← Raycast script command
```

---

## Tested With

- Mac Studio (M2 Ultra) + Mac mini (M4)
- DELL U2720Q × 2
- macOS Sequoia
- BetterDisplay v3.x / v4.x

---

## Re-install After System Reset

```bash
# 1. Install Homebrew
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

# 2. Install dependencies
brew install displayplacer
brew install --cask swiftbar

# 3. Install BetterDisplay + activate Pro license
# https://betterdisplay.pro

# 4. Clone and run installer
git clone https://github.com/sijinjeon/flipdisplay.git
cd flipdisplay
./install.sh
```

---

## License

MIT
