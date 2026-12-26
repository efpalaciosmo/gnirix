# Niri only: no GNOME Shell, GDM or bundled applications. What
# GNOME would otherwise pull in (GVfs, keyring, dconf, codecs) is declared here.
{ inputs, ... }:
{
  flake.modules.nixos.desktop =
    {
      lib,
      pkgs,
      ...
    }:
    let
      luciole = inputs.luciole.packages.${pkgs.stdenv.hostPlatform.system}.default;
      gst = with pkgs.gst_all_1; [
        gstreamer
        gst-plugins-base
        gst-plugins-good
        gst-plugins-bad
        gst-plugins-ugly
        gst-libav
        pkgs.pipewire
      ];
      schemas = p: "${p}/share/gsettings-schemas/${p.name}";
    in
    {
      programs.niri = {
        enable = true;
        useNautilus = false;
      };
      # Used when there is no ~/.config/niri/config.kdl.
      environment.etc."niri/config.kdl".source = ../../files/niri-config.kdl;

      xdg.portal = {
        enable = true;
        extraPortals = [
          pkgs.xdg-desktop-portal-gtk
          luciole
        ];
        config.niri = {
          "org.freedesktop.impl.portal.FileChooser" = lib.mkForce [
            "luciole"
            "gtk"
          ];
          "org.freedesktop.impl.portal.AppChooser" = "gtk";
          "org.freedesktop.impl.portal.Print" = "gtk";
          "org.freedesktop.impl.portal.ScreenCast" = "gnome";
        };
      };
      xdg.mime.defaultApplications."inode/directory" = "dev.noctalia.luciole.desktop";

      security.pam.services.swaylock = { };
      security.polkit.enable = true;
      programs.dconf.enable = true;
      services.gvfs.enable = true;
      services.udisks2.enable = true;
      services.upower.enable = true;
      services.accounts-daemon.enable = true;
      services.gnome.gnome-keyring.enable = true;

      systemd.user.services.gnirix-polkit-agent = {
        description = "Niri authentication agent";
        wantedBy = [ "graphical-session.target" ];
        partOf = [ "graphical-session.target" ];
        after = [ "graphical-session.target" ];
        serviceConfig = {
          ExecStart = "${pkgs.mate-polkit}/libexec/polkit-mate-authentication-agent-1";
          Restart = "on-failure";
          RestartSec = 3;
        };
      };

      fonts.packages = with pkgs; [
        adwaita-fonts
        nerd-fonts.jetbrains-mono
        noto-fonts-color-emoji
      ];

      environment.sessionVariables = {
        # Lets `gsettings` find the schemas outside GNOME.
        XDG_DATA_DIRS = [
          (schemas pkgs.gsettings-desktop-schemas)
          (schemas pkgs.blueman)
        ];
        GST_PLUGIN_SYSTEM_PATH_1_0 = lib.makeSearchPathOutput "lib" "lib/gstreamer-1.0" gst;
        # Mesa warns about every RX 9000 GPU; nothing is missing.
        MESA_VK_IGNORE_CONFORMANCE_WARNING = "true";
      };

      environment.systemPackages =
        gst
        ++ (with pkgs; [
          # Niri session
          brightnessctl
          fuzzel
          ghostty
          libnotify
          mako
          mate-polkit
          networkmanagerapplet
          playerctl
          swaybg
          swayidle
          swaylock
          waybar
          wl-clipboard
          xdg-terminal-exec
          xwayland-satellite
          # Desktop services and media
          adwaita-icon-theme
          alsa-utils
          dbus
          ffmpeg
          ffmpegthumbnailer
          glib
          libheif
          pavucontrol
          pulseaudio # pactl, used by the audio menu
          trash-cli
          xdg-user-dirs
          xdg-utils
        ])
        ++ [ luciole ];
    };
}
