# NixOS has no SELinux policy. Mandatory access control is AppArmor, next to
# the default Landlock, Yama and BPF LSMs and the kernel lockdown set in
# anticheat.nix. Flatpak applications run in their own sandbox.
{
  flake.modules.nixos.security =
    { pkgs, ... }:
    {
      security.apparmor = {
        enable = true;
        packages = [ pkgs.apparmor-profiles ];
      };
      security.auditd.enable = true;
    };
}
