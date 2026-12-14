# NixAnime — KDE Plasma 6 + NixOS Rice

An anime-inspired **midnight blue & crimson-accented frosted glass** desktop setup built on **NixOS 26.05 (Yarara)** and **KDE Plasma 6 (Wayland)**, featuring custom Aurorae window decorations (`NixAnime-Blue`), a frosted Plasma desktop theme (`NixAnime-Glass`), dual KDE color schemes (`NixAnimeBlue` & `NixAnimeBlack`), a custom-themed **Vicinae** Spotlight launcher with a native `Meta+Space` KGlobalAccel C daemon, **Konsole** pitch-black anime terminal styling, a custom **Bash prompt**, and **3/5-finger touchpad gestures**.

---

## Screenshots

### Desktop & Floating Dock (`NixAnime-Glass`)
![Desktop Overview](screenshots/01-desktop.png)

### Konsole Terminal (`NixAnime Pitch Black` + Custom Prompt)
![Konsole Terminal](screenshots/02-terminal.png)

### Vicinae Spotlight (`nix-anime-blue` + `Meta+Space`)
![Vicinae Spotlight](screenshots/03-vicinae-spotlight.png)

### Tiled Workflow (`Dolphin` + `Konsole` + `NixAnime-Blue` Aurorae)
![Tiled Apps](screenshots/04-tiled-apps.png)

### NixOS Kickoff Application Launcher
![Kickoff Menu](screenshots/05-kickoff-menu.png)

---

## Setup Breakdown

| Component | Details | Source in Repo |
|---|---|---|
| **OS** | NixOS 26.05 (Yarara) with Flakes | [`nixos/`](nixos/) |
| **DE / WM** | KDE Plasma 6 / KWin (Wayland) | [`kde/config/`](kde/config/) |
| **Window Decorations** | `NixAnime-Blue` (custom Aurorae SVG, glowing cyan borders, left `XIA` buttons) | [`kde/aurorae/NixAnime-Blue/`](kde/aurorae/NixAnime-Blue/) |
| **Plasma Theme** | `NixAnime-Glass` (frosted translucent panels & contrast shader) | [`kde/plasma/desktoptheme/NixAnime-Glass/`](kde/plasma/desktoptheme/NixAnime-Glass/) |
| **Color Schemes** | `NixAnimeBlue` (midnight blue) & `NixAnimeBlack` (OLED pitch-black) | [`kde/color-schemes/`](kde/color-schemes/) |
| **Icons & Cursors** | `Tela-blue-dark` icons, `WhiteSur-cursors` (24px) | [`kde/config/kdeglobals`](kde/config/kdeglobals) |
| **GTK 2 / 3 / 4 Theme** | `WhiteSur-Dark` + Breeze-synced `colors.css` | [`gtk/`](gtk/) |
| **Fonts** | `Noto Sans` (UI, 10pt) & `Hack` (Terminal, 13pt) with `vbgr` / `hintslight` | [`gtk/fontconfig/fonts.conf`](gtk/fontconfig/fonts.conf) |
| **Terminal** | Konsole `NixAnime` profile (`NixAnime Pitch Black`, `nixanime-bg.jpg` at 28% opacity) | [`konsole/`](konsole/) |
| **Shell Prompt** | `NixAnime` two-line RGB Bash prompt with Git branch & exit-status arrow | [`shell/bashrc-nixanime.sh`](shell/bashrc-nixanime.sh) |
| **App Launcher** | `Vicinae` (`nix-anime-blue` theme, 86% opacity + blur) + `vicinae-hotkey` daemon (`Meta+Space`) | [`vicinae/`](vicinae/) |
| **Touchpad Gestures** | `libinput-gestures` (3-finger window/overview & 5-finger workspace/spotlight) | [`gestures/libinput-gestures.conf`](gestures/libinput-gestures.conf) |
| **Wallpapers** | Makise Kurisu monochrome/crimson desktop & Konsole art + Steins;Gate RE:BOOT lockscreen | [`wallpapers/`](wallpapers/) |
| **Utilities** | ASUS ROG fan profile cycler (`toggle-fan-profile`) | [`scripts/toggle-fan-profile`](scripts/toggle-fan-profile) |

---

## Color Palette

| Role | `NixAnimeBlue` | `NixAnimeBlack` | Konsole (`NixAnime`) |
|---|---|---|---|
| **Window / Base BG** | `#0D172C` (`13,23,44`) | `#000000` (`0,0,0`) | `#000000` (`0,0,0`) |
| **View BG** | `#0A1120` (`10,17,32`) | `#000000` (`0,0,0`) | `#0A0C12` (`10,12,18`) |
| **Foreground** | `#E2EEFF` (`226,238,255`) | `#EEF2FF` (`238,242,255`) | `#EEF2FF` (`238,242,255`) |
| **Primary Accent (Cyan)** | `#38BDF8` (`56,189,248`) | `#38BDF8` (`56,189,248`) | `#38D8F8` (`56,216,248`) |
| **Secondary Accent (Crimson)** | `#F87171` (`248,113,113`) | `#FF3B6B` (`255,59,107`) | `#FF456B` (`255,69,107`) |
| **Purple / Git Branch** | `#A78BFA` (`167,139,250`) | `#BD93F9` (`189,147,249`) | `#D977FF` (`217,119,255`) |
| **Green (Positive)** | `#34D399` (`52,211,153`) | `#50FA7B` (`80,250,123`) | `#4AF2A1` (`74,242,161`) |
| **Amber / Path** | `#FBBF24` (`251,191,36`) | `#FFB86C` (`255,184,108`) | `#FFBC58` (`255,188,88`) |

---

## Repository Structure

```text
nixanime-rice/
├── README.md
├── AGENTS.md                  # Autonomous setup & adaptation playbook for AI agents
├── LICENSE
├── docs/
│   ├── CUSTOMIZATION.md       # Detailed guide to tweaking every component
│   └── KEYBINDINGS.md         # KWin shortcuts, Vicinae hotkey, touchpad gestures
├── nixos/
│   ├── flake.nix              # Flake entrypoint (nixpkgs nixos-26.05)
│   ├── configuration.nix      # Sanitized full NixOS reference configuration
│   └── modules/
│       └── rice-packages.nix  # Declarative NixOS module for all rice packages
├── kde/
│   ├── aurorae/NixAnime-Blue/ # Custom SVG window decoration theme
│   ├── plasma/desktoptheme/NixAnime-Glass/ # Self-contained frosted glass Plasma theme
│   ├── color-schemes/         # NixAnimeBlue.colors & NixAnimeBlack.colors
│   └── config/                # kdeglobals, kwinrc, plasmarc, panels, dolphin, etc.
├── konsole/                   # NixAnime.profile, NixAnime.colorscheme, konsolerc
├── shell/                     # bashrc-nixanime.sh prompt snippet
├── vicinae/                   # settings.json, nix-anime-blue.toml, Meta+Space C daemon
├── gestures/                  # libinput-gestures.conf & autostart .desktop
├── gtk/                       # GTK 2/3/4 settings & fontconfig
├── wallpapers/                # Desktop, lockscreen, and Konsole wallpapers
├── screenshots/               # Live screenshots of this setup
└── scripts/
    ├── install.sh             # Portable installer with automatic backups & dry-run
    └── toggle-fan-profile     # ASUS ROG fan/power profile toggle script
```

---

## Installation

### Quickest Way: Let an AI Agent Rice Your System

This repo includes [`AGENTS.md`](AGENTS.md) with a complete preflight, per-distro dependency playbook, safety checks, and verification steps. Spin up your terminal AI agent (Antigravity, Claude Code, Codex, OpenCode, etc.) and give it:

```text
Clone https://github.com/n3055/nixanime-rice, read AGENTS.md, inspect my Linux distro and desktop environment, and apply and adapt this rice for my system.
```

---

### 1. Install Dependencies

#### Option A: NixOS (Declarative)
Import [`nixos/modules/rice-packages.nix`](nixos/modules/rice-packages.nix) in your `/etc/nixos/configuration.nix` (or `flake.nix`), ensure your user is in the `input` group for touchpad gestures, and rebuild:

```bash
sudo nixos-rebuild switch
```

See [`nixos/configuration.nix`](nixos/configuration.nix) for the full Plasma 6 + SDDM + PipeWire + NVIDIA Optimus PRIME reference config.

#### Option B: Other Linux Distributions (KDE Plasma 6)

> **Compatibility:** Any distro running **KDE Plasma 6 (Wayland)** can apply the full rice. Users on non-KDE environments (GNOME, Hyprland, Sway, XFCE) can still reuse [`konsole/`](konsole/), [`shell/`](shell/), [`gtk/`](gtk/), and [`wallpapers/`](wallpapers/) individually.

| Distro | Support Level | Notes |
|---|---|---|
| **NixOS (25.11 / 26.05)** | Full declarative | Use [`nixos/modules/rice-packages.nix`](nixos/modules/rice-packages.nix) + `install.sh` |
| **Arch / EndeavourOS / CachyOS** | Full | Base tools via `pacman`; `vicinae`, themes & gestures via AUR |
| **Fedora KDE Spin (40+)** | Full | Base tools via `dnf`; install themes, `libinput-gestures` & `vicinae` from upstream |
| **Kubuntu (24.10+) / Neon / Debian Sid** | Full | Base tools via `apt`; install themes, `libinput-gestures` & `vicinae` from upstream |
| **openSUSE Tumbleweed** | Full | Base tools via `zypper`; install `vicinae` & themes from OBS/upstream |
| **Non-systemd (Void, Alpine, OpenRC)** | Partial | Run `install.sh --no-hotkey-build` and bind `vicinae toggle` in KDE Shortcuts |

<details>
<summary><strong>Arch Linux / EndeavourOS / CachyOS</strong></summary>

```bash
# Official repositories
sudo pacman -S --needed plasma-desktop kwin konsole dolphin spectacle \
  qt6-tools ttf-hack noto-fonts noto-fonts-emoji gcc pkgconf

# AUR (using yay or paru)
yay -S --needed vicinae-bin tela-icon-theme whitesur-gtk-theme \
  whitesur-cursor-theme-git libinput-gestures
```

</details>

<details>
<summary><strong>Fedora KDE Spin</strong></summary>

```bash
# Official repositories (KDE Plasma 6, fonts, qdbus, build tools for vicinae-hotkey)
sudo dnf install konsole dolphin spectacle qt6-qttools \
  google-noto-sans-fonts google-noto-emoji-fonts gcc pkgconf-pkg-config systemd-devel

# Hack font + upstream themes/tools (check latest releases if not using a COPR)
# - Hack font: https://github.com/source-foundry/Hack/releases
# - Tela icon theme (Tela-blue-dark): https://github.com/vinceliuice/Tela-icon-theme
# - WhiteSur GTK & cursors: https://github.com/vinceliuice/WhiteSur-gtk-theme & WhiteSur-cursors
# - libinput-gestures: https://github.com/bulletmark/libinput-gestures
# - Vicinae launcher: https://vicinae.com
```

</details>

<details>
<summary><strong>Kubuntu (24.10+) / KDE Neon / Debian (Plasma 6)</strong></summary>

```bash
# Official repositories
sudo apt update && sudo apt install -y konsole dolphin kde-spectacle \
  qt6-tools-dev-tools fonts-hack fonts-noto-core fonts-noto-color-emoji \
  gcc pkg-config libsystemd-dev libinput-tools

# Install upstream themes & tools into ~/.local/share or /usr/local:
# - Tela icon theme (Tela-blue-dark): https://github.com/vinceliuice/Tela-icon-theme
# - WhiteSur GTK & cursors: https://github.com/vinceliuice/WhiteSur-gtk-theme & WhiteSur-cursors
# - libinput-gestures: https://github.com/bulletmark/libinput-gestures
# - Vicinae launcher: https://vicinae.com
```

</details>

<details>
<summary><strong>openSUSE Tumbleweed</strong></summary>

```bash
sudo zypper install konsole dolphin spectacle qt6-tools-qdbus \
  hack-fonts noto-sans-fonts noto-coloremoji-fonts gcc pkg-config systemd-devel

# Install Tela-blue-dark, WhiteSur-Dark/cursors, libinput-gestures & Vicinae from OBS or upstream
```

</details>

For `libinput-gestures` on **any** distro, add your user to the `input` group and re-login:
```bash
sudo usermod -aG input "$USER"
```

> **Non-NixOS tip:** After running `install.sh`, open **System Settings → Application Launcher** (right-click the top-left menu) if you want to replace the default `NixOS` icon/label with your distro's logo.

---

### 2. Clone & Run the Installer

```bash
git clone https://github.com/n3055/nixanime-rice.git
cd nixanime-rice

# Preview every action without modifying your home directory:
./scripts/install.sh --dry-run

# Apply the full rice (automatically backs up existing configs to ~/.config/nixanime-backup-*):
./scripts/install.sh
```

#### Useful Installer Flags
| Flag | Effect |
|---|---|
| `--color-scheme blue \| black` | Apply `NixAnimeBlue` (midnight blue, default) or `NixAnimeBlack` (pitch black) |
| `--skip-plasma-layout` | Keep your current KDE panels/applets (skips `plasma-org.kde.plasma.desktop-appletsrc`) |
| `--no-hotkey-build` | Skip compiling/enabling `vicinae-hotkey.service` (`Meta+Space`) |
| `--no-backup` | Skip creating `~/.config/nixanime-backup-*` |
| `--dry-run` | Print planned operations without touching any files |

### 3. Apply & Reload
Log out and log back in (or reboot) so KWin, `plasmashell`, `vicinae.desktop`, `vicinae-hotkey.service`, and `libinput-gestures` all start with the new configuration.

---

## Customization & Keybindings

- Read **[`docs/CUSTOMIZATION.md`](docs/CUSTOMIZATION.md)** to customize:
  - Switching between `NixAnimeBlue` and `NixAnimeBlack`
  - Changing Aurorae titlebar buttons (`XIA` left vs right) and border glow
  - Adjusting `NixAnime-Glass` blur strength and panel thickness
  - Swapping Konsole background artwork, opacity, and the Bash prompt host badge
  - Adapting `Vicinae` dimensions/opacity and building custom touchpad gestures
- Read **[`docs/KEYBINDINGS.md`](docs/KEYBINDINGS.md)** for the full keyboard shortcut, tiling, and 3/5-finger touchpad gesture reference.

---

## Restoring a Backup

Every run of `install.sh` (unless `--no-backup` is passed) saves overwritten files to:
```text
~/.config/nixanime-backup-YYYYMMDD-HHMMSS/
```
Copy files back from that directory and run `kquitapp6 plasmashell && kstart plasmashell` (or re-login) to revert.

---

## License

Themes and scripts are licensed under **GPL-3.0** (see [`LICENSE`](LICENSE)). Bundled wallpapers belong to their respective creators.
