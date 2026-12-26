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
        # real hardware: Secure Boot and the disk layout.
        desktop = pkgs.testers.runNixOSTest {
          name = "desktop";
          node.specialArgs = { inherit inputs settings; };
          node.pkgsReadOnly = false;
          nodes.machine = {
            imports = builtins.attrValues (
              removeAttrs nixos [
                "boot"
                "disko"
              ]
            );
            virtualisation.memorySize = 4096;
            system.stateVersion = "26.11";
          };
          testScript = ''
            machine.wait_for_unit("multi-user.target")
            machine.wait_for_unit("greetd.service")
            machine.wait_for_unit("firewalld.service")
            machine.succeed("test -f /run/current-system/sw/share/wayland-sessions/niri.desktop")
            machine.succeed("swapon --show=NAME --noheadings | grep -q zram")
            machine.succeed("su - ${settings.username} -c 'zsh -ic true'")

            # Anti-cheat: signed modules still load while enforced.
            machine.fail("journalctl -b | grep -q 'Key was rejected'")
            machine.succeed("cmp $(${pkgs.jq}/bin/jq -r '.\"org.nixos.bootspec.v1\".kernel' /run/booted-system/boot.json) /run/booted-system/kernel")
            machine.succeed("grep -q '\\[integrity\\]' /sys/kernel/security/lockdown")
            machine.succeed("grep -qx Y /sys/module/module/parameters/sig_enforce")
            machine.succeed("grep -q bpf /sys/kernel/security/lsm")
            machine.succeed("grep -qx 1 /proc/sys/kernel/kexec_load_disabled")
            machine.succeed("modprobe ntsync && modprobe tcp_bbr")
            machine.succeed("sysctl -n net.ipv4.tcp_congestion_control | grep -qx bbr")

            # Firewall, and SSH listening on tailscale0 only (tailscaled creates it).
            machine.succeed("firewall-cmd --get-default-zone | grep -qx public")
            machine.succeed("firewall-cmd --info-policy=lan-apps")
            machine.wait_for_unit("sshd.socket")
            machine.succeed("ss -tlnH 'sport = :22' | grep -q '%tailscale0:22'")
            machine.fail("ss -tlnH 'sport = :22' | grep -v '%tailscale0:22' | grep -q .")

            # No language runtimes besides python3.
            machine.fail("su - ${settings.username} -c 'command -v node || command -v uv || command -v fnm'")

            machine.succeed("firewall-cmd --info-policy=lan-apps | grep -q steam-streaming")

            # Home Manager: dotfile links, Oh My Zsh and dark theme.
            machine.wait_for_unit("home-manager-${settings.username}.service")
            machine.succeed("readlink -m /home/${settings.username}/.config/niri | grep -qx /home/${settings.username}/${settings.dotfiles.directory}/packages/niri/.config/niri")
            machine.succeed("test -f /home/${settings.username}/.oh-my-zsh/custom/plugins/zsh-autosuggestions/zsh-autosuggestions.plugin.zsh")
            machine.succeed("test -x /usr/bin/zsh -a -x /bin/bash")
            machine.succeed("su - ${settings.username} -c 'gsettings list-keys org.gnome.desktop.interface | grep -qx accent-color'")
            machine.succeed("test -f /run/current-system/sw/share/xdg-desktop-portal/portals/luciole.portal")
            machine.succeed("su - ${settings.username} -c 'command -v pactl blueman-manager xdg-terminal-exec gnirix-check-anticheat amd-smi'")

            # Identity, security and systemd features.
            machine.succeed("su - ${settings.username} -c 'git config user.email' | grep -qx ${settings.email}")
            machine.succeed("grep -q apparmor /sys/kernel/security/lsm")
            for unit in ["userborn", "systemd-oomd", "systemd-resolved", "auditd", "apparmor"]:
                machine.wait_for_unit(unit + ".service")
            status, report = machine.execute("gnirix-check-anticheat")
            print(report)
          '';
        };
      };
    };
}
