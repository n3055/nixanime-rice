# Keybindings & Touchpad Gestures

## Launcher & System

| Shortcut | Action | Handler |
|---|---|---|
| `Meta + Space` | Toggle Vicinae Spotlight Launcher | `vicinae-hotkey` (`KGlobalAccel` daemon) |
| `Meta + V` | Show Clipboard History at Mouse | Plasma Shell |
| `Meta + L` | Lock Session | `ksmserver` |
| `Meta + B` | Cycle Power Profile | `org_kde_powerdevil` |
| `Meta + 1..9` | Activate Dock / Task Manager Entry `1..9` | Plasma Shell |

---

## Window Management & KWin Tiling

| Shortcut | Action |
|---|---|
| `Meta + Left / Right / Up / Down` | Quick Tile Window Left / Right / Top / Bottom |
| `Meta + T` | Toggle Custom Tiles Editor (default 25% / 50% / 25% 3-column layout) |
| `Meta + PgUp` / `Meta + PgDown` | Maximize / Minimize Window |
| `Meta + Tab` / `Meta + Shift + Tab` | Walk Through Windows (Forward / Reverse) |
| `Meta + Alt + Left / Right / Up / Down` | Switch Focus to Window in Direction |
| `Meta + Shift + Left / Right` | Move Window to Previous / Next Screen |
| `Meta + Ctrl + Esc` | Kill Window |

---

## Virtual Desktops & Overviews

| Shortcut | Action |
|---|---|
| `Meta + W` | Toggle Overview |
| `Meta + G` | Toggle Grid View |
| `Meta + D` | Peek at Desktop |
| `Meta + F9` / `Meta + F10` | Present Windows (Current Desktop / All Desktops) |
| `Meta + Ctrl + Left / Right` | Switch One Desktop Left / Right |
| `Meta + Ctrl + Shift + Left / Right` | Move Window One Desktop Left / Right |
| `Meta + F1..F4` | Jump Directly to Desktop `1..4` |

---

## Touchpad Gestures (`libinput-gestures`)

> 2-finger scroll/pinch and 4-finger 1:1 workspace/overview swipes are handled natively by KWin + libinput on Wayland.

| Fingers | Gesture | Action |
|---|---|---|
| **3** | Swipe Left / Right | Switch Window Left / Right |
| **3** | Swipe Up | Expose (Present Windows — Current Desktop) |
| **3** | Swipe Down | Show Desktop |
| **3** | Pinch In / Out | Overview / Show Desktop |
| **5** | Swipe Up / Pinch In | Toggle Application Launcher (Kickoff) |
| **5** | Swipe Down | Show Desktop |
| **5** | Swipe Left / Right | Switch One Desktop Right / Left |
| **5** | Pinch Out | Toggle Vicinae Spotlight |
