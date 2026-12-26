# GNOME and Niri, both selectable from GDM.
{ inputs, ... }:
{
  flake.modules.nixos.desktop =
    { pkgs, ... }:
    {
      services.displayManager.gdm.enable = true;
      services.desktopManager.gnome.enable = true;
      programs.niri.enable = true;

      # Minimal GNOME: no bundled app collection.
      services.gnome.core-apps.enable = false;
      environment.gnome.excludePackages = [ pkgs.gnome-tour ];

      xdg.portal = {
        enable = true;
        extraPortals = [
          pkgs.xdg-desktop-portal-gnome
          pkgs.xdg-desktop-portal-gtk
        ];
      };

      # Niri's screen locker needs its PAM service.
      security.pam.services.swaylock = { };

      fonts.packages = with pkgs; [
        adwaita-fonts
        nerd-fonts.jetbrains-mono
        nerd-fonts.blex-mono
        inter
      ];

      environment.systemPackages = with pkgs; [
        # Niri session
        brightnessctl
        fuzzel
        ghostty
        libnotify
        mako
        playerctl
        swaybg
        swayidle
        swaylock
        waybar
        wl-clipboard
        xwayland-satellite
        networkmanagerapplet
        mate-polkit
        zathura
        # Minimal GNOME
        nautilus
        gnome-control-center
        gnome-software
        adwaita-icon-theme
        # File manager used by the Niri key bindings
        inputs.luciole.packages.${pkgs.stdenv.hostPlatform.system}.default
      ];
    };
}
