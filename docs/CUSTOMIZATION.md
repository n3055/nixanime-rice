# Customization Guide

Every piece of **NixAnime** is modular and easy to tweak. Below is where each setting lives and how to customize it for your own machine.

---

## 1. Switching Between Midnight Blue & Pitch Black

Two KDE color schemes are included:
- **`NixAnimeBlue`** — Deep midnight navy (`#0D172C` windows, `#0A1120` views, `#38BDF8` sky-cyan accents).
- **`NixAnimeBlack`** — Pure OLED pitch-black (`#000000` backgrounds, `#FF3B6B` crimson focus, `#38BDF8` cyan hover).

Switch at any time via CLI or **System Settings → Colors & Themes → Colors**:
```bash
plasma-apply-colorscheme NixAnimeBlue
# or
plasma-apply-colorscheme NixAnimeBlack
```

---

## 2. KDE Panels & Dock Layout (`NixAnime-Glass`)

### Panel Thickness, Visibility & Floating Mode
Edit `~/.config/plasmashellrc`:
- `[PlasmaViews][Panel 2]` (Bottom Dock):
  - `floating=1` — Rounded floating dock (`0` = edge-to-edge)
  - `panelVisibility=2` — Auto-hide / Dodge windows (`0` = always visible, `1` = auto-hide)
  - `thickness=54` — Dock height in pixels
- `[PlasmaViews][Panel 50]` (Top Bar):
  - `floating=0` — Full-width top bar
  - `thickness=34` — Top bar height in pixels

### Top Bar Kickoff Icon & Label
By default, the top-left Kickoff button uses the NixOS snowflake icon (`icon=nix-snowflake`, `menuLabel=NixOS`) in `~/.config/plasma-org.kde.plasma.desktop-appletsrc` under `[Containments][50][Applets][51][Configuration][General]`.
If you are on Arch, Fedora, or another distro, change `icon=` and `menuLabel=` (or right-click the top-left menu → **Configure Application Launcher...**).

### Bottom Dock Pinned Apps
Edit `launchers=` in `~/.config/plasma-org.kde.plasma.desktop-appletsrc` under `[Containments][2][Applets][5][Configuration][General]`, or simply right-click apps on the dock → **Pin to Task Manager**.

### Frosted Glass Blur & Contrast
1. **Blur strength** (`~/.config/kwinrc` → `[Effect-blur]`):
   ```ini
   BlurStrength=6
   NoiseStrength=0
   ```
   Increase `BlurStrength` (range `1–15`) for stronger frosting.
2. **Plasma contrast/saturation** (`~/.local/share/plasma/desktoptheme/NixAnime-Glass/plasmarc`):
   ```ini
   [ContrastEffect]
   enabled=true
   contrast=1.05
   intensity=1.12
   saturation=1.40
   ```

---

## 3. Window Decorations (`NixAnime-Blue` Aurorae)

Configured in `~/.config/kwinrc` under `[org.kde.kdecoration2]`:
```ini
[org.kde.kdecoration2]
ButtonsOnLeft=XIA
ButtonsOnRight=
library=org.kde.kwin.aurorae.v2
theme=__aurorae__svg__NixAnime-Blue
```
- **Titlebar buttons:** `X` = Close, `I` = Minimize, `A` = Maximize. Move them to the right (`ButtonsOnLeft=` and `ButtonsOnRight=IAX`) if you prefer standard Linux/Windows placement, and update `~/.local/share/aurorae/themes/NixAnime-Blue/NixAnime-Bluerc` (`LeftButtons=` / `RightButtons=`).
- **Animation speed & slide:** In `~/.config/kwinrc` (`[Effect-slide]` `Duration=350`) and `~/.config/kdeglobals` (`AnimationDurationFactor=0.75`).

---

## 4. Konsole Terminal & Bash Prompt

### Konsole Background Image & Opacity
Edit `~/.local/share/konsole/NixAnime.colorscheme` under `[General]`:
```ini
Wallpaper=/path/to/your/image.jpg
WallpaperOpacity=0.28
Opacity=1
```
- Lower `WallpaperOpacity` (e.g., `0.15`) if you want less background artwork behind code.
- Set `Opacity=0.92` and `Blur=true` if you prefer translucent blurred terminal windows instead of pitch-black (`#000000`).

### Konsole Font & Padding
Edit `~/.local/share/konsole/NixAnime.profile`:
```ini
Font=Hack,13,-1,5,400,0,0,0,0,0,0,0,0,0,0,1
LineSpacing=2
TerminalMargin=14
```

### Bash Prompt (`NixAnime`)
The prompt in `~/.config/nixanime/bashrc-nixanime.sh` renders:
```text
◈ user@host ~/dir (branch)
❯
```
- To customize the host label (e.g., show `nixos` or `arch` regardless of hostname), add to `~/.bashrc` before sourcing:
  ```bash
  export NIXANIME_HOST_LABEL="nixos"
  ```
- Prompt colors use 24-bit RGB escapes: crimson diamond (`255;69;107`), cyan host & prompt arrow (`56;216;248`), amber path (`255;188;88`), purple Git branch (`217;119;255`). On non-zero exit codes, the `❯` arrow turns crimson (`255;69;107`).

---

## 5. Vicinae Spotlight & `Meta+Space` Hotkey

### Theme & Window Geometry
- **Colors:** `~/.local/share/vicinae/themes/nix-anime-blue.toml`
- **Window size, opacity & blur:** `~/.config/vicinae/settings.json`:
  ```json
  "launcher_window": {
    "opacity": 0.86,
    "blur": { "enabled": true },
    "size": { "width": 820, "height": 520 },
    "client_side_decorations": { "rounding": 14, "border_width": 1 }
  }
  ```

### Changing the `Meta+Space` Hotkey
The lightweight C daemon [`vicinae/hotkey/vicinae-hotkey.c`](../vicinae/hotkey/vicinae-hotkey.c) registers `Vicinae Spotlight → Toggle Spotlight` with `org.kde.KGlobalAccel` on `Meta+Space`.
- You can rebind it directly in **System Settings → Keyboard → Shortcuts → Vicinae Spotlight → Toggle Spotlight** without recompiling!
- Or edit `META_SPACE` in `vicinae-hotkey.c` and rebuild via `make -C vicinae/hotkey install`.

---

## 6. Touchpad Gestures (`libinput-gestures`)

Edit `~/.config/libinput-gestures.conf`:
- On **Arch / Fedora / Debian** where KDE 6 ships `qdbus6` or `qdbus-qt6`, ensure commands use your system's `qdbus` binary (`install.sh` auto-detects this).
- Reload after editing:
  ```bash
  libinput-gestures-setup restart
  ```
- Adjust touchpad scroll speed & tap-to-click in `~/.config/kcminputrc` (or **System Settings → Mouse & Touchpad → Touchpad**).

---

## 7. Hardware-Specific Extras

- **NVIDIA Optimus PRIME & ASUS ROG:** [`nixos/configuration.nix`](../nixos/configuration.nix) includes Intel/NVIDIA PRIME offload bus IDs (`PCI:0:2:0` / `PCI:1:0:0`) and `services.asusd.enable = true`. Verify your PCI bus IDs with `lspci | grep -E "VGA|3D"` before enabling PRIME offload, or remove the NVIDIA/ASUS blocks if on different hardware.
- **Fan Profile Toggle:** [`scripts/toggle-fan-profile`](../scripts/toggle-fan-profile) uses `asusctl profile next` + `notify-send` and only applies to ASUS laptops running `asusd`.
