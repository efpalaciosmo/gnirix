# Dotfiles: Home Manager links each path to the git checkout itself
# (mkOutOfStoreSymlink), so files stay editable, new files inside a linked
# directory appear at once and nothing is pinned in flake.lock. Directories
# that applications share with other files are linked file by file.
{
  flake.modules.homeManager.dotfiles =
    {
      config,
      lib,
      pkgs,
      settings,
      ...
    }:
    let
      checkout = "${config.home.homeDirectory}/${settings.dotfiles.directory}";

      packages = {
        git = [ ".gitconfig" ];
        shell-container = [
          ".bashrc"
          ".profile"
          ".zshrc"
          ".local/bin/fedora-terminal"
        ];
        starship = [ ".config/starship.toml" ];
        vi = [
          ".vimrc"
          ".vim"
        ];
        fastfetch = [ ".config/fastfetch" ];
        btop = [ ".config/btop" ];
        claude = [
          ".claude/CLAUDE.md"
          ".claude/settings.json"
          ".claude/statusline.sh"
          ".claude/hooks"
        ];
        opencode = [
          ".config/opencode/cli.json"
          ".config/opencode/opencode.json"
          ".config/opencode/themes"
        ];
        ghostty = [
          ".config/ghostty"
          ".config/xdg-terminals.list"
        ];
        niri = [
          ".config/niri"
          ".config/xdg-desktop-portal/niri-portals.conf"
        ];
        waybar = [ ".config/waybar" ];
        mako = [ ".config/mako" ];
        fuzzel = [ ".config/fuzzel" ];
        desktop = [
          ".config/fontconfig/fonts.conf"
          ".config/gtk-3.0/settings.ini"
          ".config/gtk-4.0/settings.ini"
          ".config/swaylock"
          ".local/share/applications/virt-manager.desktop"
        ];
        luciole = [
          ".config/luciole"
          ".local/share/luciole/scripts"
        ];
      };

      links = lib.concatMapAttrs (
        package: paths:
        lib.genAttrs paths (path: {
          source = config.lib.file.mkOutOfStoreSymlink "${checkout}/packages/${package}/${path}";
        })
      ) packages;

      # What ~/.zshrc loads from $HOME, from nixpkgs instead of a git clone.
      ohMyZsh = pkgs.runCommand "oh-my-zsh-with-plugins" { } ''
        cp -r --no-preserve=mode ${pkgs.oh-my-zsh}/share/oh-my-zsh $out
        mkdir -p $out/custom/plugins
        ln -s ${pkgs.zsh-autosuggestions.src} $out/custom/plugins/zsh-autosuggestions
        ln -s ${pkgs.zsh-syntax-highlighting.src} $out/custom/plugins/zsh-syntax-highlighting
      '';

      # The dotfiles' Waybar/niri autostart starts these units by name.
      clipboard = type: arguments: {
        Unit = {
          Description = "Session-only ${type} clipboard history";
          PartOf = [ "graphical-session.target" ];
          After = [ "graphical-session.target" ];
        };
        Service = {
          ExecStart = "${pkgs.wl-clipboard}/bin/wl-paste ${arguments} --watch %h/.config/fuzzel/scripts/clipboard-history store ${type}";
          Restart = "on-failure";
          RestartSec = 3;
        };
      };
    in
    {
      home.username = settings.username;
      home.homeDirectory = "/home/${settings.username}";
      home.stateVersion = "26.11";

      home.file = links // {
        ".oh-my-zsh".source = ohMyZsh;
      };

      dconf.settings = {
        "org/gnome/desktop/interface" = {
          color-scheme = "prefer-dark";
          gtk-theme = "Adwaita";
          icon-theme = "Adwaita";
          cursor-theme = "Adwaita";
          cursor-size = 24;
          font-name = "Adwaita Sans 12";
          document-font-name = "Adwaita Sans 12";
          monospace-font-name = "JetBrainsMono Nerd Font 12";
          accent-color = "orange";
        };
        "org/gnome/desktop/wm/preferences" = {
          titlebar-font = "Adwaita Sans Bold 12";
          titlebar-uses-system-font = true;
        };
      };

      systemd.user.services = {
        dotfiles-clone = {
          Unit = {
            Description = "Clone the dotfiles checkout on first login";
            ConditionPathExists = "!${checkout}";
          };
          Service = {
            Type = "oneshot";
            ExecStart = "${pkgs.git}/bin/git clone --branch ${settings.dotfiles.branch} ${settings.dotfiles.repository} ${checkout}";
            Restart = "on-failure";
            RestartSec = "30s";
          };
          Install.WantedBy = [ "default.target" ];
        };
        dotfiles-clipboard-text = clipboard "text" "--no-newline --type text";
        dotfiles-clipboard-image = clipboard "image/png" "--type image/png";
      };
    };
}
