# Desktop helper commands (./files) and Flatpak setup and updates.
{
  flake.modules.nixos.tools =
    { pkgs, ... }:
    let
      python =
        name: libraries:
        pkgs.writers.writePython3Bin name {
          inherit libraries;
          doCheck = false;
        } (builtins.readFile ../../files/${name});

      gameProfile = python "gnirix-game-profile" [ pkgs.python3Packages.dbus-python ];

      userService = {
        wantedBy = [ "graphical-session.target" ];
        partOf = [ "graphical-session.target" ];
        after = [ "graphical-session.target" ];
      };
    in
    {
      environment.systemPackages = [
        (python "gnirix-check-boot" [ ])
        (python "gnirix-refresh-rate" [ ])
        (pkgs.writeShellScriptBin "gnirix-background" (builtins.readFile ../../files/gnirix-background))
      ];

      # Flathub for the user, from its current descriptor (no pinned copy).
      # GTK 3 Flatpaks need the dark theme variant named explicitly.
      systemd.user.services.flathub-setup = userService // {
        description = "Register Flathub for the user";
        unitConfig.StartLimitIntervalSec = 0;
        path = [ pkgs.flatpak ];
        script = ''
          flatpak remote-add --user --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
          for app in app.zen_browser.zen com.brave.Browser com.dec05eba.gpu_screen_recorder \
            org.libreoffice.LibreOffice; do
            flatpak override --user --env=GTK_THEME=Adwaita:dark "$app"
          done
        '';
        serviceConfig = {
          Type = "oneshot";
          Restart = "on-failure";
          RestartSec = "1min";
        };
      };

      systemd.user.services.flatpak-update = {
        description = "Update the user's Flatpaks";
        serviceConfig = {
          Type = "oneshot";
          ExecStart = "${pkgs.flatpak}/bin/flatpak update --user --noninteractive";
        };
      };
      systemd.user.timers.flatpak-update = {
        wantedBy = [ "timers.target" ];
        timerConfig = {
          OnCalendar = "weekly";
          Persistent = true;
          RandomizedDelaySec = "1h";
        };
      };

      systemd.user.services.gnirix-game-profile = userService // {
        description = "Temporary performance profile for focused games in Niri";
        unitConfig.ConditionEnvironment = "NIRI_SOCKET";
        serviceConfig = {
          ExecStart = "${gameProfile}/bin/gnirix-game-profile";
          Restart = "on-failure";
          RestartSec = "5s";
        };
      };
    };
}
