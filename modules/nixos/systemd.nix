# systemd features beyond the NixOS defaults.
{
  flake.modules.nixos.systemd = {
    # Users are created by systemd-sysusers' successor in NixOS, without Perl.
    services.userborn.enable = true;
    services.dbus.implementation = "broker";
    # DNS through systemd-resolved; NetworkManager and Tailscale integrate.
    services.resolved.enable = true;
    # Kill the offending cgroup under memory pressure, before the desktop stalls.
    systemd.oomd = {
      enable = true;
      enableRootSlice = true;
      enableSystemSlice = true;
      enableUserSlices = true;
    };
    boot.tmp.useTmpfs = true;
  };
}
