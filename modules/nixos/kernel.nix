# Kernel: the newest mainline kernel packaged by NixOS, with the sched_ext
# scheduler scx_lavd and a fallback boot entry with the long-term kernel.
# Both kernels, and every module they ship, come prebuilt from
# cache.nixos.org, so a kernel update is a download, not a compile.
{
  flake.modules.nixos.kernel =
    { lib, pkgs, ... }:
    {
      boot.kernelPackages = pkgs.linuxPackages_latest;

      # Low-latency sched_ext scheduler (mainline since 6.12). If it fails, the
      # kernel falls back to its built-in scheduler. `scxctl` switches
      # schedulers at runtime.
      services.scx-loader = {
        enable = true;
        config.default_sched = "scx_lavd";
      };

      # "lts-kernel" boot entry: the default NixOS kernel (long-term series),
      # in case a new mainline release breaks something.
      specialisation.lts-kernel.configuration = {
        system.nixos.tags = [ "lts-kernel" ];
        boot.kernelPackages = lib.mkForce pkgs.linuxPackages;
      };

      boot.kernelParams = [ "transparent_hugepage=madvise" ];
      boot.kernel.sysctl = {
        "vm.swappiness" = 100; # zram only: swap early
        "vm.page-cluster" = 0;
        "kernel.split_lock_mitigate" = 0;
      };
    };
}
