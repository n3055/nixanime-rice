# Declarative NixOS module containing all packages used by the NixAnime rice.
# Import this in /etc/nixos/configuration.nix or flake.nix.

{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    # KDE Plasma & SDDM theming
    whitesur-kde
    whitesur-gtk-theme
    whitesur-cursors
    tela-icon-theme
    kdePackages.sddm-kcm
    kdePackages.qt6ct

    # Launcher, gestures & desktop utilities
    vicinae
    libinput-gestures
    wl-clipboard

    # Fonts
    hack-font
    noto-fonts
    noto-fonts-color-emoji

    # Build tools for vicinae-hotkey (Meta+Space KGlobalAccel C daemon)
    gcc
    pkg-config
    systemd.dev

    # Optional ASUS ROG fan profile control (used by scripts/toggle-fan-profile)
    asusctl
  ];

  # Ensure Hack & Noto fonts are registered with fontconfig
  fonts.packages = with pkgs; [
    hack-font
    noto-fonts
    noto-fonts-color-emoji
  ];
}
