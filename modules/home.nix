# Tus dotfiles de la rama home, enlazados archivo por archivo como hacía Stow.
# Los archivos no se copian a este repo: vienen del input `dotfiles`. Solo se
# reescriben las rutas que en NixOS no existen (/usr/bin, /usr/libexec, ...).
{ config, lib, pkgs, inputs, user, ... }:
let
  src = inputs.dotfiles + "/packages";

  # Mismos paquetes Stow que el Makefile de la rama home.
  stowPackages = [
    "git" "shell-container" "starship" "vi" "fastfetch" "btop" "claude"
    "opencode" "ghostty" "niri" "waybar" "mako" "fuzzel" "desktop" "gnome" "luciole"
  ];

  # Copia de packages/ con las rutas de Fedora cambiadas por las de NixOS.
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

  # Lista los archivos del árbol fuente (sin IFD) y apunta cada uno a la copia parcheada.
  filesOf = pkg:
    let base = src + "/${pkg}";
    in map
      (path: builtins.unsafeDiscardStringContext (lib.removePrefix "${toString base}/" (toString path)))
      (lib.filesystem.listFilesRecursive base);

  linksFor = pkg: lib.listToAttrs (map
    (rel: lib.nameValuePair rel { source = "${patched}/${pkg}/${rel}"; })
    (filesOf pkg));
in
{
  home.username = user.username;
  home.homeDirectory = "/home/${user.username}";
  home.stateVersion = "26.11";

  home.file = lib.mkMerge (map linksFor stowPackages);

  # Lo que tus scripts y tu shell llaman y no viene en el sistema.
  home.packages = with pkgs; [
    starship zoxide fzf fd ripgrep bat jq gh fnm uv neovim
    cliphist wtype grim slurp wl-clipboard jq libnotify
    bluez pavucontrol
  ];

  programs.home-manager.enable = true;
}
