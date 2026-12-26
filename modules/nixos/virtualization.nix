# QEMU/KVM through libvirt with UEFI, virtual TPM, virtio-fs and the default
# NAT network. Local, active `wheel` sessions need no password.
{
  flake.modules.nixos.virtualization =
    { config, pkgs, ... }:
    {
      virtualisation.libvirtd = {
        enable = true;
        qemu = {
          package = pkgs.qemu_kvm;
          swtpm.enable = true;
          vhostUserPackages = [ pkgs.virtiofsd ];
        };
      };
      programs.virt-manager.enable = true;
      environment.systemPackages = with pkgs; [
        passt
        virt-viewer
      ];
      services.firewalld.packages = [ config.virtualisation.libvirtd.package ];
      systemd.tmpfiles.rules = [
        "d /var/lib/libvirt/qemu/networks/autostart 0755 root root -"
        "L /var/lib/libvirt/qemu/networks/autostart/default.xml - - - - ../default.xml"
      ];
      environment.sessionVariables.LIBVIRT_DEFAULT_URI = "qemu:///system";
      security.polkit.extraConfig = ''
        polkit.addRule(function(action, subject) {
          var actions = ["org.libvirt.unix.manage", "org.libvirt.unix.monitor"];
          if (subject.local && subject.active && subject.isInGroup("wheel") &&
              actions.indexOf(action.id) !== -1) {
            return polkit.Result.YES;
          }
        });
      '';
    };
}
