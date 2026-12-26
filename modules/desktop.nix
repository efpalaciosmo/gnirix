# GNOME y Niri seleccionables desde GDM, con las mismas piezas que Gniri.
{ config, lib, pkgs, inputs, ... }:
{
  services.displayManager.gdm.enable = true;
  services.desktopManager.gnome.enable = true;
  programs.niri.enable = true;

  # Sin la colección completa de apps de GNOME, como en Gniri.
  services.gnome.core-apps.enable = false;
  environment.gnome.excludePackages = [ pkgs.gnome-tour ];

  xdg.portal = {
    enable = true;
    extraPortals = [ pkgs.xdg-desktop-portal-gnome pkgs.xdg-desktop-portal-gtk ];
  };

  # Bloqueo de pantalla de Niri (swaylock necesita su entrada PAM).
  security.pam.services.swaylock = { };

  fonts.packages = with pkgs; [
    adwaita-fonts
    nerd-fonts.jetbrains-mono
    nerd-fonts.blex-mono
    inter
  ];

  environment.systemPackages = with pkgs; [
    # Sesión Niri (packages/niri.txt de Gniri)
    brightnessctl fuzzel ghostty libnotify mako playerctl
    swaybg swayidle swaylock waybar wl-clipboard xwayland-satellite
    networkmanagerapplet mate-polkit
    zathura
    # GNOME mínimo
    nautilus gnome-control-center gnome-software
    adwaita-icon-theme
    # Gestor de archivos de tu config
    inputs.luciole.packages.${pkgs.stdenv.hostPlatform.system}.default
  ];
}
