# Dotfiles from the `home` branch of github:efpalaciosmo/dotfiles, linked file
# by file like GNU Stow does. Files are not copied into this repository; only
# paths that do not exist on NixOS (/usr/bin, /usr/libexec, /usr/share) are
# rewritten at build time. `nix flake update dotfiles` pulls new commits.
{
  flake.modules.homeManager.dotfiles =
    {
      lib,
      pkgs,
      inputs,
      settings,
      ...
    }:
    let
      src = inputs.dotfiles + "/packages";

      # Same Stow packages as the branch's Makefile.
      stowPackages = [
        "git"
        "shell-container"
        "starship"
        "vi"
        "fastfetch"
        "btop"
        "claude"
        "opencode"
        "ghostty"
        "niri"
        "waybar"
        "mako"
        "fuzzel"
        "desktop"
        "gnome"
        "luciole"
      ];

      patched = pkgs.runCommand "dotfiles-nixos" { } ''
        cp -r --no-preserve=ownership ${src} $out
        chmod -R u+w $out
        cd $out
        substituteInPlace niri/.config/niri/autostart.kdl \
          --replace-fail "/usr/libexec/polkit-mate-authentication-agent-1" \
                         "${pkgs.mate-polkit}/libexec/polkit-mate-authentication-agent-1"
        substituteInPlace fuzzel/.config/systemd/user/dotfiles-clipboard-text.service \
                          fuzzel/.config/systemd/user/dotfiles-clipboard-image.service \
          --replace-fail "/usr/bin/wl-paste" "${pkgs.wl-clipboard}/bin/wl-paste"
        substituteInPlace shell-container/.zshrc \
          --replace-fail "/usr/share/zsh-autosuggestions" "${pkgs.zsh-autosuggestions}/share/zsh-autosuggestions" \
          --replace-fail "/usr/share/zsh-syntax-highlighting" "${pkgs.zsh-syntax-highlighting}/share/zsh-syntax-highlighting"
        substituteInPlace shell-container/.bashrc \
          --replace-fail "/usr/share/bash-completion" "/run/current-system/sw/share/bash-completion"
        substituteInPlace gnome/.local/bin/dotfiles-gnome \
          --replace-fail "#!/usr/bin/python3" "#!/usr/bin/env python3"
      '';

      # Lists files from the source tree (no import-from-derivation) and points
      # each one at the patched copy.
      filesOf =
        pkg:
        let
          base = src + "/${pkg}";
        in
        map (
          path: builtins.unsafeDiscardStringContext (lib.removePrefix "${toString base}/" (toString path))
        ) (lib.filesystem.listFilesRecursive base);

      linksFor =
        pkg:
        lib.listToAttrs (
          map (rel: lib.nameValuePair rel { source = "${patched}/${pkg}/${rel}"; }) (filesOf pkg)
        );
    in
    {
      home.username = settings.username;
      home.homeDirectory = "/home/${settings.username}";
      home.stateVersion = "26.11";

      home.file = lib.mkMerge (map linksFor stowPackages);

      # Tools that the shell configuration and scripts call.
      home.packages = with pkgs; [
        starship
        zoxide
        fzf
        fd
        ripgrep
        bat
        jq
        gh
        fnm
        uv
        neovim
        cliphist
        wtype
        grim
        slurp
        wl-clipboard
        libnotify
        bluez
        pavucontrol
      ];

      programs.home-manager.enable = true;
    };
}
