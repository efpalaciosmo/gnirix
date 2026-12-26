# `nix flake check`: formatting, a VM test of the desktop and the full system
# build (which includes the kernel module check in modules/nixos/hardware.nix).
{
  inputs,
  config,
  self,
  ...
}:
let
  settings = import ../settings.nix;
  nixos = config.flake.modules.nixos;
in
{
  perSystem =
    { pkgs, ... }:
    {
      formatter = pkgs.nixfmt-tree;

      checks = {
        format = pkgs.runCommand "format" { nativeBuildInputs = [ pkgs.nixfmt ]; } ''
          cd ${self}
          find . -name '*.nix' -exec nixfmt --check {} +
          touch $out
        '';

        toplevel = self.nixosConfigurations.${settings.hostName}.config.system.build.toplevel;

        # Boots the real configuration in a VM, without the parts that need
        # real hardware: Secure Boot, disk layout and the v3 kernel.
        desktop = pkgs.testers.runNixOSTest {
          name = "desktop";
          node.specialArgs = { inherit inputs settings; };
          node.pkgsReadOnly = false;
          nodes.machine = {
            imports = builtins.attrValues (
              removeAttrs nixos [
                "boot"
                "disko"
                "kernel"
              ]
            );
            virtualisation.memorySize = 4096;
            system.stateVersion = "26.11";
          };
          testScript = ''
            machine.wait_for_unit("multi-user.target")
            machine.wait_for_unit("display-manager.service")
            machine.wait_for_unit("home-manager-${settings.username}.service")
            machine.succeed("test -L /home/${settings.username}/.config/niri/config.kdl")
            machine.succeed("test -f /run/current-system/sw/share/wayland-sessions/niri.desktop")
            machine.succeed("swapon --show=NAME --noheadings | grep -q zram")
            machine.succeed("lsmod | grep -q uinput || test -e /dev/uinput")
            machine.succeed("su - ${settings.username} -c 'zsh -ic true'")
          '';
        };
      };
    };
}
