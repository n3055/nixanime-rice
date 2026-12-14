# AGENTS.md — Autonomous Setup & Adaptation Guide

This file is written for AI coding/system agents (Antigravity, Claude Code, Codex, OpenCode, etc.) tasked with applying and adapting the **NixAnime** rice from `https://github.com/n3055/nixanime-rice` onto a user's Linux machine.

Follow these steps in order. **Never blindly overwrite `/etc/nixos/configuration.nix`, `/etc/nixos/hardware-configuration.nix`, or a user's Plasma layout without checking the host system and confirming choices first.**

---

## 1. Repository Map

- `scripts/install.sh` — Portable installer supporting `--dry-run`, `--color-scheme <blue|black>`, `--skip-plasma-layout`, `--no-hotkey-build`, `--no-backup`. Automatically backs up overwritten files to `~/.config/nixanime-backup-<YYYYMMDD-HHMMSS>/`.
- `kde/aurorae/NixAnime-Blue/` — Self-contained Aurorae SVG window decoration theme (`XIA` left buttons, glowing cyan borders).
- `kde/plasma/desktoptheme/NixAnime-Glass/` — Self-contained frosted glass Plasma 6 desktop theme (all upstream symlinks already dereferenced).
- `kde/color-schemes/` — `NixAnimeBlue.colors` (midnight navy) and `NixAnimeBlack.colors` (OLED pitch-black).
- `kde/config/` — `kdeglobals`, `kwinrc`, `plasmarc`, `plasmashellrc`, `krunnerrc`, `dolphinrc`, `kscreenlockerrc`, `plasma-org.kde.plasma.desktop-appletsrc`, `kcminputrc`.
- `konsole/` — `NixAnime.profile`, `NixAnime.colorscheme`, `konsolerc`.
- `shell/bashrc-nixanime.sh` — Two-line RGB Bash prompt with Git branch & exit-code arrow (`NIXANIME_HOST_LABEL` overrides `@host`).
- `vicinae/` — `settings.json`, `themes/nix-anime-blue.toml`, `autostart/vicinae.desktop`, and `hotkey/` (`vicinae-hotkey.c` + `Makefile` + `vicinae-hotkey.service` registering `Meta+Space` via `org.kde.KGlobalAccel` and `sd-bus`).
- `gestures/` — `libinput-gestures.conf` and `autostart/libinput-gestures.desktop`.
- `gtk/` — GTK 2/3/4 settings (`WhiteSur-Dark`, `Tela-blue-dark`, `WhiteSur-cursors`) and `fontconfig/fonts.conf`.
- `wallpapers/` — `kurisu-monochrome.jpg`, `steinsgate-reboot.jpg`, `konsole-kurisu.jpg`.
- `nixos/` — Reference `flake.nix`, sanitized `configuration.nix`, and `modules/rice-packages.nix`.

Templated placeholders inside repo configs (`__HOME__`, `__WALLPAPER_DIR__`, `__VICINAE_BIN__`, `__QDBUS_BIN__`) are automatically substituted by `scripts/install.sh`.

---

## 2. Preflight Check (Run First)

Inspect the target machine before making any changes:

```bash
cat /etc/os-release
echo "DESKTOP=$XDG_CURRENT_DESKTOP SESSION=$XDG_SESSION_TYPE"
plasmashell --version 2>/dev/null || true
kwin_wayland --version 2>/dev/null || kwin_x11 --version 2>/dev/null || true
ps -p 1 -o comm=
command -v vicinae qdbus6 qdbus-qt6 qdbus libinput-gestures gcc pkg-config konsole
lspci | grep -E "VGA|3D" || true
```

### Compatibility Decision Matrix

1. **KDE Plasma 6 + Wayland (NixOS, Arch, Fedora KDE, Kubuntu 24.10+, openSUSE Tumbleweed):**
   - Full setup supported. Proceed with dependency installation + `scripts/install.sh`.
2. **KDE Plasma 6 + X11:**
   - Themes, color schemes, Konsole, Bash prompt, GTK, and `libinput-gestures` work.
   - Warn the user that Vicinae `layer_shell` and native 4-finger Wayland KWin gestures are Wayland-specific.
3. **KDE Plasma 5:**
   - Do **not** run full `install.sh` blindly (Aurorae `metadata.json` / Plasma 6 panel configs / `kwriteconfig6` target Plasma 6). Offer only Konsole, Bash prompt, GTK, and wallpapers, or ask before adapting configs manually.
4. **Non-KDE Desktops (GNOME, Hyprland, Sway, XFCE, i3):**
   - Do **not** overwrite KDE configs or run full `install.sh`.
   - Ask if the user wants only the compatible parts installed manually:
     - `konsole/` (if they use Konsole)
     - `shell/bashrc-nixanime.sh` (Bash prompt)
     - `gtk/` + `WhiteSur-Dark` / `Tela-blue-dark` / `WhiteSur-cursors`
     - `vicinae/settings.json` + `vicinae/themes/nix-anime-blue.toml` (disable `layer_shell` on X11; use compositor/DE keybind instead of `vicinae-hotkey.c`)
     - `wallpapers/`

---

## 3. Confirm User Preferences Before Applying

Ask the user (briefly, in one message) before modifying their system:
1. **Color scheme:** `NixAnimeBlue` (midnight navy, default) or `NixAnimeBlack` (pitch-black OLED)?
2. **Panel & dock layout:** Apply the top bar + floating bottom dock layout, or pass `--skip-plasma-layout` to keep their existing panels?
3. **Shell prompt:** Source `shell/bashrc-nixanime.sh` in `~/.bashrc`? (And ask if they want a custom `NIXANIME_HOST_LABEL`.)
4. **Privilege escalation:** Confirm before running `sudo` for system packages or `sudo usermod -aG input "$USER"`.

---

## 4. Per-System Dependency Playbook

Install missing dependencies according to the detected OS **before** running `scripts/install.sh`.

### A. NixOS
- **Do NOT overwrite** the user's `/etc/nixos/configuration.nix` or `/etc/nixos/hardware-configuration.nix` with `nixos/configuration.nix` (that file is only a reference, and includes hardware-specific NVIDIA Optimus PRIME + ASUS ROG settings).
- Instead:
  1. Copy `nixos/modules/rice-packages.nix` into their `/etc/nixos/` directory (or merge its package list into their existing `environment.systemPackages` and `fonts.packages`).
  2. Ensure `services.desktopManager.plasma6.enable = true;` is enabled and `"input"` is in `users.users.<user>.extraGroups` (for `libinput-gestures`).
  3. Run `sudo nixos-rebuild switch` (or `nixos-rebuild switch --flake ...` if they use Flakes).
  4. Note: If `gcc`, `pkg-config`, or `systemd.dev` are not installed globally, build `vicinae-hotkey` using:
     ```bash
     nix-shell -p gcc pkg-config systemd.dev --run 'make -C vicinae/hotkey install'
     ```

### B. Arch Linux / EndeavourOS / CachyOS
```bash
sudo pacman -S --needed plasma-desktop kwin konsole dolphin spectacle \
  qt6-tools ttf-hack noto-fonts noto-fonts-emoji gcc pkgconf

# Using yay (or paru) for AUR packages:
yay -S --needed vicinae-bin tela-icon-theme whitesur-gtk-theme \
  whitesur-cursor-theme-git libinput-gestures
```
Add user to `input` group: `sudo usermod -aG input "$USER"`.

### C. Fedora KDE Spin
```bash
sudo dnf install -y konsole dolphin spectacle qt6-qttools \
  google-noto-sans-fonts google-noto-emoji-fonts gcc pkgconf-pkg-config systemd-devel
```
Then install the upstream/third-party pieces if not already present:
- **Hack font:** Install `Hack` into `~/.local/share/fonts/` from `https://github.com/source-foundry/Hack/releases` and run `fc-cache -f`.
- **Tela-blue-dark icons:** Clone `https://github.com/vinceliuice/Tela-icon-theme` and run `./install.sh -n blue` (installs `Tela-blue` / `Tela-blue-dark` to `~/.local/share/icons/`).
- **WhiteSur GTK & cursors:** Clone `https://github.com/vinceliuice/WhiteSur-gtk-theme` (`./install.sh -c Dark`) and `https://github.com/vinceliuice/WhiteSur-cursors` (`./install.sh`).
- **libinput-gestures:** Clone `https://github.com/bulletmark/libinput-gestures` and run `sudo make install`, then `sudo usermod -aG input "$USER"`.
- **Vicinae:** Install from `https://vicinae.com` (official release/AppImage/source). If unavailable, inform the user and pass `--no-hotkey-build` if needed.

### D. Kubuntu (24.10+) / KDE Neon / Debian (Plasma 6)
```bash
sudo apt update && sudo apt install -y konsole dolphin kde-spectacle \
  qt6-tools-dev-tools fonts-hack fonts-noto-core fonts-noto-color-emoji \
  gcc pkg-config libsystemd-dev libinput-tools
```
Install `Tela-blue-dark`, `WhiteSur-Dark`, `WhiteSur-cursors`, `libinput-gestures`, and `Vicinae` using the same upstream repos listed under Fedora above, and run `sudo usermod -aG input "$USER"`.

### E. openSUSE Tumbleweed
```bash
sudo zypper install -y konsole dolphin spectacle qt6-tools-qdbus \
  hack-fonts noto-sans-fonts noto-coloremoji-fonts gcc pkg-config systemd-devel
```
Install `Tela-blue-dark`, `WhiteSur-Dark`, `WhiteSur-cursors`, `libinput-gestures`, and `Vicinae` from OBS or upstream repos, and run `sudo usermod -aG input "$USER"`.

### F. Non-Systemd Distros (Void, Alpine, Gentoo OpenRC, Artix)
- `vicinae-hotkey.c` relies on `libsystemd` (`sd-bus`) and a systemd `--user` unit.
- Always pass `--no-hotkey-build` to `scripts/install.sh` and configure `Meta+Space -> vicinae toggle` in **System Settings → Keyboard → Shortcuts** (or the user's WM config) instead.

---

## 5. Apply the Rice Safely

1. Clone the repository (e.g., `git clone https://github.com/n3055/nixanime-rice.git && cd nixanime-rice`).
2. Always preview first:
   ```bash
   ./scripts/install.sh --dry-run
   ```
3. Run the installer with the user's chosen flags:
   ```bash
   ./scripts/install.sh --color-scheme blue   # or black / --skip-plasma-layout / --no-hotkey-build
   ```
4. **Distro-specific post-install adjustments:**
   - **Non-NixOS Kickoff branding:** Unless the user is on NixOS, replace `icon=nix-snowflake` and `menuLabel=NixOS` in `~/.config/plasma-org.kde.plasma.desktop-appletsrc` (e.g., `icon=start-here-kde` and remove/rename `menuLabel=`).
   - **Touchpad settings:** `install.sh` intentionally does not overwrite hardware-specific touchpad device sections in `~/.config/kcminputrc`. If the user wants tap-to-click / scroll tuning, verify with `kcminputrc` or KDE System Settings.
   - **ASUS ROG script:** `~/.local/bin/toggle-fan-profile` requires `asusctl`; remove it or ignore it on non-ASUS hardware.

---

## 6. Verification & Rollback

Run these checks after installation:

```bash
# 1. Verify themes & color schemes exist
ls -d ~/.local/share/aurorae/themes/NixAnime-Blue \
      ~/.local/share/plasma/desktoptheme/NixAnime-Glass \
      ~/.local/share/color-schemes/NixAnime*.colors

# 2. Verify fonts
fc-list | grep -iE "Hack|Noto Sans" | head -n 10

# 3. Verify Vicinae & hotkey service (if systemd + Vicinae installed)
command -v vicinae && systemctl --user status vicinae-hotkey.service --no-pager || true

# 4. Verify libinput-gestures
groups | grep -q '\binput\b' && echo "input group OK" || echo "NOTE: user must re-login for input group"
```

To reload Plasma & KWin inside an active session:
```bash
qdbus6 org.kde.KWin /KWin reconfigure 2>/dev/null || qdbus org.kde.KWin /KWin reconfigure 2>/dev/null || true
kquitapp6 plasmashell && kstart plasmashell
```
(Advise the user to log out and back in if `input` group membership or autostart entries were newly added.)

### Rollback
If anything needs to be reverted, restore files from the backup directory created by `install.sh`:
```bash
ls -d ~/.config/nixanime-backup-*
cp -a ~/.config/nixanime-backup-<TIMESTAMP>/. ~/
```
