# greetd with Noctalia Greeter, in Adwaita Dark with an orange accent. tty3 stays available for
# recovery.
{
  flake.modules.nixos.greeter =
    { pkgs, ... }:
    {
      services.displayManager.noctalia-greeter = {
        enable = true;
        cursorTheme.package = pkgs.adwaita-icon-theme;
        settings = {
          session.default = "Niri";
          appearance = {
            scheme = "Synced";
            theme_mode = "dark";
            font_family = "JetBrainsMono Nerd Font";
            corner_radius_scale = 1.6;
            hide_logo = true;
            scheme_selector_position = "hidden";
            power_buttons_position = "bottom-right";
            palette = {
              primary = "#ff7800";
              on_primary = "#1d1d20";
              secondary = "#ff9c5b";
              on_secondary = "#1d1d20";
              tertiary = "#99c1f1";
              on_tertiary = "#1d1d20";
              error = "#ff938c";
              on_error = "#1d1d20";
              surface = "#1d1d20";
              on_surface = "#ffffff";
              surface_variant = "#242428";
              on_surface_variant = "#c0bfbc";
              outline = "#45454a";
              shadow = "#000000";
              hover = "#ff9c5b";
              on_hover = "#1d1d20";
            };
            wallpaper = {
              path = "${pkgs.gnome-backgrounds}/share/backgrounds/gnome/tubes-d.jxl";
              fill_mode = "crop";
            };
          };
          clock = {
            time_font_size = 96;
            date_font_size = 18;
            date_format = "%A, %-d %B";
          };
          idle.timeout = 600;
          cursor.size = 24;
        };
      };
      security.pam.services.greetd.enableGnomeKeyring = true;
      environment.pathsToLink = [ "/share/wayland-sessions" ];
    };
}
