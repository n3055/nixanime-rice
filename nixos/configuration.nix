# NixOS System Configuration (sanitized reference for NixAnime KDE Plasma 6 rice)
# Replace placeholder user/hardware values and include your own ./hardware-configuration.nix.

{ config, pkgs, ... }:

{
  imports = [
    ./hardware-configuration.nix
  ];

  # Bootloader
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  # Latest kernel
  boot.kernelPackages = pkgs.linuxPackages_latest;

  networking.hostName = "nixos";
  networking.networkmanager.enable = true;

  # Locale & timezone (customize to your region)
  time.timeZone = "Asia/Kolkata";
  i18n.defaultLocale = "en_IN";

  # Display & Windowing: KDE Plasma 6 + SDDM
  services.xserver.enable = true;
  services.xserver.videoDrivers = [ "nvidia" ]; # Remove/change if not using NVIDIA

  services.displayManager.sddm.enable = true;
  services.desktopManager.plasma6.enable = true;

  services.xserver.xkb = {
    layout = "us";
    variant = "";
  };

  # Graphics & NVIDIA Optimus PRIME (Intel iGPU + NVIDIA dGPU offload)
  # Remove this block if you are on AMD/Intel-only or desktop NVIDIA.
  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };

  hardware.nvidia = {
    modesetting.enable = true;
    powerManagement.enable = true;
    powerManagement.finegrained = true;
    open = true;
    nvidiaSettings = true;
    package = config.boot.kernelPackages.nvidiaPackages.stable;
    prime = {
      offload = {
        enable = true;
        enableOffloadCmd = true;
      };
      intelBusId = "PCI:0:2:0";
      nvidiaBusId = "PCI:1:0:0";
    };
  };

  # Audio (PipeWire)
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  # Bluetooth & Printing
  hardware.bluetooth.enable = true;
  services.blueman.enable = true;
  services.printing.enable = true;

  # ASUS ROG laptop support (needed for scripts/toggle-fan-profile)
  services.asusd.enable = true;
  systemd.tmpfiles.rules = [
    "d /etc/asusd 0755 root root -"
  ];

  # Swap & Gaming optimizations
  zramSwap = {
    enable = true;
    algorithm = "zstd";
    memoryPercent = 50;
  };

  swapDevices = [
    {
      device = "/var/lib/swapfile";
      size = 16 * 1024;
    }
  ];

  programs.gamemode = {
    enable = true;
    enableRenice = true;
  };

  # User account (replace with your username & details)
  users.users."youruser" = {
    isNormalUser = true;
    description = "Your Name";
    extraGroups = [ "networkmanager" "wheel" "docker" "input" ]; # "input" needed for libinput-gestures
    packages = with pkgs; [
      kdePackages.kate
    ];
  };

  programs.firefox.enable = true;
  programs.steam.enable = true;
  programs.nix-ld.enable = true;

  nixpkgs.config.allowUnfree = true;
  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  programs.ssh.startAgent = true;

  programs.git = {
    enable = true;
    config = {
      user.name = "youruser";
      user.email = "you@example.com";
      init.defaultBranch = "main";
    };
  };

  virtualisation.docker.enable = true;
  system.stateVersion = "26.05";
}
