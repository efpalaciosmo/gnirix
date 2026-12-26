# Lo que la imagen de Gniri hace en el sistema, en NixOS.
{ config, lib, pkgs, user, ... }:
{
  networking.hostName = user.hostName;
  time.timeZone = user.timeZone;
  i18n.defaultLocale = "en_US.UTF-8";
  i18n.extraLocaleSettings.LC_TIME = "es_CO.UTF-8";

  users.users.${user.username} = {
    isNormalUser = true;
    description = user.description;
    extraGroups = [ "wheel" "networkmanager" "video" "audio" "input" "uinput" "i2c" ];
    shell = pkgs.zsh;
  };
  programs.zsh.enable = true;

  # --- Nix ---
  nix.settings = {
    experimental-features = [ "nix-command" "flakes" ];
    auto-optimise-store = true;
    trusted-users = [ "root" user.username ];
  };
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 30d";
  };
  nixpkgs.config.allowUnfree = true;

  # Igual que Gniri: prepara la actualización el domingo 10:00 (hasta 30 min
  # de retraso, recupera si estaba apagado) y nunca reinicia sola.
  system.autoUpgrade = {
    enable = true;
    flake = "/home/${user.username}/nixos#${user.hostName}";
    flags = [ "--update-input" "nixpkgs" "--update-input" "nix-cachyos-kernel" ];
    # Deja flake.lock modificado en ~/nixos para que lo revises y hagas commit.
    operation = "boot";
    dates = "Sun 10:00";
    randomizedDelaySec = "30min";
    persistent = true;
    allowReboot = false;
  };

  # --- Red ---
  networking.networkmanager = {
    enable = true;
    plugins = [ pkgs.networkmanager-openvpn ];
  };
  networking.firewall.enable = true;
  services.tailscale.enable = true;
  services.openssh.enable = false;

  # --- Hardware y energía ---
  hardware.graphics.enable = true;
  hardware.bluetooth.enable = true;
  services.fwupd.enable = true;
  services.smartd.enable = true;
  services.fstrim.enable = true;
  services.tuned.enable = true;
  services.power-profiles-daemon.enable = false;   # tuned-ppd lo reemplaza
  zramSwap = {
    enable = true;
    algorithm = "zstd";
    memoryPercent = 50;
  };

  # --- Audio ---
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    pulse.enable = true;
    wireplumber.enable = true;
  };

  # --- Invitado en VM (para probar antes del equipo principal) ---
  services.qemuGuest.enable = true;
  services.spice-vdagentd.enable = true;

  # --- Contenedores y apps ---
  virtualisation.podman = {
    enable = true;
    dockerCompat = true;
  };
  services.flatpak.enable = true;

  # Claves de seguridad sin cambiar la política de login (como en Gniri).
  services.udev.packages = [ pkgs.libu2f-host pkgs.yubikey-personalization ];

  environment.systemPackages = with pkgs; [
    btop curl distrobox fastfetch git gnumake python3 skopeo stow gnutar
    traceroute unzip vim xz
    pam_u2f
    ethtool iw lm_sensors nvme-cli pciutils usbutils nvtop
    libva-utils vulkan-tools mesa-demos libimobiledevice
  ];
}
