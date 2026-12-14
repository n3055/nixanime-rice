#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
WALLPAPER_DIR="$HOME/.local/share/wallpapers/nixanime"
BACKUP_DIR="$HOME/.config/nixanime-backup-$(date +%Y%m%d-%H%M%S)"

DRY_RUN=false
DO_BACKUP=true
SKIP_PLASMA_LAYOUT=false
BUILD_HOTKEY=true
COLOR_SCHEME="blue"

usage() {
  cat << 'EOF'
NixAnime Rice Installer (KDE Plasma 6 / Wayland)

Usage: ./scripts/install.sh [options]

Options:
  --color-scheme <blue|black>  Choose KDE color scheme: NixAnimeBlue (default) or NixAnimeBlack
  --skip-plasma-layout         Keep your existing panels/applets (skip plasma-org.kde.plasma.desktop-appletsrc)
  --no-hotkey-build            Skip compiling/enabling the vicinae-hotkey C daemon
  --no-backup                  Do not back up existing files before overwriting
  --dry-run                    Print planned actions without modifying any files
  -h, --help                   Show this help message
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --color-scheme)
      COLOR_SCHEME="${2:-}"
      if [[ "$COLOR_SCHEME" != "blue" && "$COLOR_SCHEME" != "black" ]]; then
        echo "Error: --color-scheme must be 'blue' or 'black'." >&2
        exit 1
      fi
      shift 2
      ;;
    --skip-plasma-layout)
      SKIP_PLASMA_LAYOUT=true
      shift
      ;;
    --no-hotkey-build)
      BUILD_HOTKEY=false
      shift
      ;;
    --no-backup)
      DO_BACKUP=false
      shift
      ;;
    --dry-run)
      DRY_RUN=true
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "Unknown option: $1" >&2
      usage
      exit 1
      ;;
  esac
done

log()  { printf '\033[1;36m[nixanime]\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m[warn]\033[0m %s\n' "$*"; }

run() {
  if $DRY_RUN; then
    printf '  [dry-run] %s\n' "$*"
  else
    "$@"
  fi
}

backup_file() {
  local target="$1"
  if $DO_BACKUP && [[ -e "$target" || -L "$target" ]]; then
    local rel="${target#"$HOME/"}"
    local dest="$BACKUP_DIR/$rel"
    if $DRY_RUN; then
      printf '  [dry-run] backup %s -> %s\n' "$target" "$dest"
    else
      mkdir -p "$(dirname "$dest")"
      cp -a "$target" "$dest"
    fi
  fi
}

install_file() {
  local src="$1"
  local dst="$2"
  backup_file "$dst"
  if $DRY_RUN; then
    printf '  [dry-run] install %s -> %s\n' "$src" "$dst"
  else
    mkdir -p "$(dirname "$dst")"
    cp -f "$src" "$dst"
  fi
}

install_template() {
  local src="$1"
  local dst="$2"
  backup_file "$dst"
  if $DRY_RUN; then
    printf '  [dry-run] template %s -> %s\n' "$src" "$dst"
  else
    mkdir -p "$(dirname "$dst")"
    sed \
      -e "s|__HOME__|$HOME|g" \
      -e "s|__WALLPAPER_DIR__|$WALLPAPER_DIR|g" \
      -e "s|__VICINAE_BIN__|$VICINAE_BIN|g" \
      -e "s|__QDBUS_BIN__|$QDBUS_BIN|g" \
      "$src" > "$dst"
  fi
}

# Detect binaries dynamically for cross-distro & NixOS portability
VICINAE_BIN="$(command -v vicinae 2>/dev/null || true)"
if [[ -z "$VICINAE_BIN" ]]; then
  VICINAE_BIN="$(ls -1 /nix/store/*-vicinae-*/bin/vicinae 2>/dev/null | head -n 1 || true)"
fi
if [[ -z "$VICINAE_BIN" ]]; then
  VICINAE_BIN="vicinae"
  warn "vicinae not found in PATH; templating as 'vicinae'. Install vicinae to enable Spotlight."
fi

QDBUS_BIN="$(command -v qdbus6 2>/dev/null || command -v qdbus-qt6 2>/dev/null || command -v qdbus 2>/dev/null || echo qdbus)"

log "Repo:         $REPO_DIR"
log "Color scheme: $COLOR_SCHEME"
log "Vicinae bin:  $VICINAE_BIN"
log "qdbus bin:    $QDBUS_BIN"
if $DO_BACKUP && ! $DRY_RUN; then
  log "Backups:      $BACKUP_DIR"
fi

# 1. Wallpapers
log "Installing wallpapers..."
run mkdir -p "$WALLPAPER_DIR"
install_file "$REPO_DIR/wallpapers/kurisu-monochrome.jpg" "$WALLPAPER_DIR/kurisu-monochrome.jpg"
install_file "$REPO_DIR/wallpapers/steinsgate-reboot.jpg" "$WALLPAPER_DIR/steinsgate-reboot.jpg"
install_file "$REPO_DIR/wallpapers/konsole-kurisu.jpg"    "$WALLPAPER_DIR/konsole-kurisu.jpg"

# 2. KDE Themes & Color Schemes
log "Installing Aurorae, Plasma Glass theme, and KDE color schemes..."
run mkdir -p "$HOME/.local/share/aurorae/themes"
run mkdir -p "$HOME/.local/share/plasma/desktoptheme"
run mkdir -p "$HOME/.local/share/color-schemes"
if $DRY_RUN; then
  printf '  [dry-run] copy NixAnime-Blue -> %s/.local/share/aurorae/themes/NixAnime-Blue\n' "$HOME"
  printf '  [dry-run] copy NixAnime-Glass -> %s/.local/share/plasma/desktoptheme/NixAnime-Glass\n' "$HOME"
else
  rm -rf "$HOME/.local/share/aurorae/themes/NixAnime-Blue"
  cp -r "$REPO_DIR/kde/aurorae/NixAnime-Blue" "$HOME/.local/share/aurorae/themes/"
  rm -rf "$HOME/.local/share/plasma/desktoptheme/NixAnime-Glass"
  cp -r "$REPO_DIR/kde/plasma/desktoptheme/NixAnime-Glass" "$HOME/.local/share/plasma/desktoptheme/"
fi
install_file "$REPO_DIR/kde/color-schemes/NixAnimeBlue.colors"  "$HOME/.local/share/color-schemes/NixAnimeBlue.colors"
install_file "$REPO_DIR/kde/color-schemes/NixAnimeBlack.colors" "$HOME/.local/share/color-schemes/NixAnimeBlack.colors"

# 3. KDE Configs
log "Installing KDE Plasma & KWin configurations..."
install_file "$REPO_DIR/kde/config/kdeglobals"    "$HOME/.config/kdeglobals"
install_file "$REPO_DIR/kde/config/kwinrc"        "$HOME/.config/kwinrc"
install_file "$REPO_DIR/kde/config/plasmashellrc" "$HOME/.config/plasmashellrc"
install_file "$REPO_DIR/kde/config/krunnerrc"      "$HOME/.config/krunnerrc"
install_file "$REPO_DIR/kde/config/dolphinrc"     "$HOME/.config/dolphinrc"
install_template "$REPO_DIR/kde/config/plasmarc"       "$HOME/.config/plasmarc"
install_template "$REPO_DIR/kde/config/kscreenlockerrc" "$HOME/.config/kscreenlockerrc"

if ! $SKIP_PLASMA_LAYOUT; then
  install_template "$REPO_DIR/kde/config/plasma-org.kde.plasma.desktop-appletsrc" \
    "$HOME/.config/plasma-org.kde.plasma.desktop-appletsrc"
else
  log "Skipping panel/applet layout (--skip-plasma-layout)."
fi

# Apply cursor theme cleanly without overwriting hardware-specific touchpad IDs
if ! $DRY_RUN && command -v kwriteconfig6 >/dev/null 2>&1; then
  kwriteconfig6 --file kcminputrc --group Mouse --key cursorTheme WhiteSur-cursors || true
elif $DRY_RUN; then
  printf '  [dry-run] kwriteconfig6 --file kcminputrc --group Mouse --key cursorTheme WhiteSur-cursors\n'
fi

# Apply selected color scheme to kdeglobals & konsolerc
if [[ "$COLOR_SCHEME" == "black" ]] && ! $DRY_RUN; then
  if command -v plasma-apply-colorscheme >/dev/null 2>&1; then
    plasma-apply-colorscheme NixAnimeBlack || true
  fi
elif [[ "$COLOR_SCHEME" == "blue" ]] && ! $DRY_RUN; then
  if command -v plasma-apply-colorscheme >/dev/null 2>&1; then
    plasma-apply-colorscheme NixAnimeBlue || true
  fi
fi

# 4. Konsole
log "Installing Konsole profile & colorscheme..."
install_file "$REPO_DIR/wallpapers/konsole-kurisu.jpg"      "$HOME/.local/share/konsole/nixanime-bg.jpg"
install_file "$REPO_DIR/konsole/NixAnime.profile"           "$HOME/.local/share/konsole/NixAnime.profile"
install_template "$REPO_DIR/konsole/NixAnime.colorscheme"   "$HOME/.local/share/konsole/NixAnime.colorscheme"
install_file "$REPO_DIR/konsole/konsolerc"                  "$HOME/.config/konsolerc"

# 5. Shell Prompt
log "Installing NixAnime bash prompt..."
install_file "$REPO_DIR/shell/bashrc-nixanime.sh" "$HOME/.config/nixanime/bashrc-nixanime.sh"
BASHRC_LINE='[ -f "$HOME/.config/nixanime/bashrc-nixanime.sh" ] && source "$HOME/.config/nixanime/bashrc-nixanime.sh"'
if ! $DRY_RUN; then
  touch "$HOME/.bashrc"
  if ! grep -Fq "bashrc-nixanime.sh" "$HOME/.bashrc"; then
    backup_file "$HOME/.bashrc"
    printf '\n# NixAnime prompt\n%s\n' "$BASHRC_LINE" >> "$HOME/.bashrc"
  fi
else
  printf '  [dry-run] ensure %s/.bashrc sources bashrc-nixanime.sh\n' "$HOME"
fi

# 6. GTK & Fontconfig
log "Installing GTK 2/3/4 and Fontconfig settings..."
for f in settings.ini gtk.css colors.css; do
  install_file "$REPO_DIR/gtk/gtk-3.0/$f" "$HOME/.config/gtk-3.0/$f"
  install_file "$REPO_DIR/gtk/gtk-4.0/$f" "$HOME/.config/gtk-4.0/$f"
done
install_file "$REPO_DIR/gtk/gtkrc-2.0"            "$HOME/.gtkrc-2.0"
install_file "$REPO_DIR/gtk/fontconfig/fonts.conf" "$HOME/.config/fontconfig/fonts.conf"

# 7. Vicinae Spotlight & Hotkey Daemon
log "Installing Vicinae configuration, theme, and autostart..."
install_file "$REPO_DIR/vicinae/settings.json"                "$HOME/.config/vicinae/settings.json"
install_file "$REPO_DIR/vicinae/themes/nix-anime-blue.toml"   "$HOME/.local/share/vicinae/themes/nix-anime-blue.toml"
install_template "$REPO_DIR/vicinae/autostart/vicinae.desktop" "$HOME/.config/autostart/vicinae.desktop"

if $BUILD_HOTKEY; then
  if command -v gcc >/dev/null 2>&1 && pkg-config --exists libsystemd 2>/dev/null; then
    log "Building and installing vicinae-hotkey (Meta+Space daemon)..."
    if $DRY_RUN; then
      printf '  [dry-run] make -C %s/vicinae/hotkey VICINAE_BIN=%s\n' "$REPO_DIR" "$VICINAE_BIN"
      printf '  [dry-run] install vicinae-hotkey -> %s/.local/bin/vicinae-hotkey\n' "$HOME"
    else
      make -C "$REPO_DIR/vicinae/hotkey" VICINAE_BIN="$VICINAE_BIN" clean all
      mkdir -p "$HOME/.local/bin"
      install -m755 "$REPO_DIR/vicinae/hotkey/vicinae-hotkey" "$HOME/.local/bin/vicinae-hotkey"
    fi
    install_template "$REPO_DIR/vicinae/hotkey/vicinae-hotkey.service" \
      "$HOME/.config/systemd/user/vicinae-hotkey.service"
    if ! $DRY_RUN && command -v systemctl >/dev/null 2>&1; then
      systemctl --user daemon-reload || true
      systemctl --user enable --now vicinae-hotkey.service || warn "Could not start vicinae-hotkey.service (run manually inside session)."
    fi
  else
    warn "gcc or libsystemd dev headers not found; skipping vicinae-hotkey build."
    warn "On NixOS, build manually with: nix-shell -p gcc pkg-config systemd.dev --run 'make -C \"$REPO_DIR/vicinae/hotkey\" install'"
  fi
fi

# 8. Touchpad Gestures & Helper Scripts
log "Installing libinput-gestures configuration and helper scripts..."
install_template "$REPO_DIR/gestures/libinput-gestures.conf"       "$HOME/.config/libinput-gestures.conf"
install_file "$REPO_DIR/gestures/autostart/libinput-gestures.desktop" "$HOME/.config/autostart/libinput-gestures.desktop"
install_file "$REPO_DIR/scripts/toggle-fan-profile"                "$HOME/.local/bin/toggle-fan-profile"
run chmod +x "$HOME/.local/bin/toggle-fan-profile"

# 9. Refresh caches & Plasma if active
if ! $DRY_RUN; then
  command -v fc-cache >/dev/null 2>&1 && fc-cache -f >/dev/null 2>&1 || true
  if [[ -n "${WAYLAND_DISPLAY:-}" || -n "${DISPLAY:-}" ]]; then
    "$QDBUS_BIN" org.kde.KWin /KWin reconfigure >/dev/null 2>&1 || true
  fi
fi

log "Installation complete!"
cat << 'EOF'

Next steps:
  1. Ensure required icon/cursor/GTK themes are installed:
       - Tela-blue-dark (icons)
       - WhiteSur-cursors (cursor)
       - WhiteSur-Dark (GTK theme)
       - Hack & Noto Sans fonts
  2. For touchpad gestures, ensure your user is in the 'input' group:
       sudo usermod -aG input "$USER"
  3. Log out and log back in (or restart plasmashell) for all Plasma panel,
     Aurorae, and autostart changes to take full effect.
EOF
