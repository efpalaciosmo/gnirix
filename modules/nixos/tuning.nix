# Memory, network, gaming and console settings.
{
  flake.modules.nixos.tuning =
    { lib, pkgs, ... }:
    {
      services.zram-generator = {
        enable = true;
        settings.zram0 = {
          zram-size = "min(ram, 4096 + ram / 2, 16384)";
          compression-algorithm = "zstd(level=1)";
        };
      };

      boot.kernelModules = [
        "tcp_bbr"
        "ntsync"
        "uinput"
      ];
      boot.kernel.sysctl = {
        "vm.page-cluster" = 0;
        "net.core.default_qdisc" = "fq";
        "net.ipv4.tcp_congestion_control" = "bbr";
      };
      services.udev.extraRules = ''
        KERNEL=="ntsync", SUBSYSTEM=="misc", TAG+="uaccess", OPTIONS+="static_node=ntsync"
      '';

      # Adwaita Dark with the orange accent on the virtual consoles.
      boot.consoleLogLevel = lib.mkDefault 3;
      console = {
        earlySetup = true;
        font = "${pkgs.kbd}/share/consolefonts/latarcyrheb-sun32.psfu.gz";
        colors = [
          "1d1d20"
          "c01c28"
          "2ec27e"
          "ff7800"
          "3584e4"
          "9141ac"
          "33c7de"
          "c0bfbc"
          "36363a"
          "ed333b"
          "57e389"
          "ff9c5b"
          "62a0ea"
          "c061cb"
          "4fd2fd"
          "ffffff"
        ];
      };
    };
}
