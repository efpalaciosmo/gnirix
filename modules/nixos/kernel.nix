# CachyOS kernel built for x86-64-v3, the sched_ext scheduler scx_lavd and a
# fallback boot entry with the stock NixOS kernel.
#
# The kernel derivation comes from github:xddxdd/nix-cachyos-kernel and is
# built with this flake's nixpkgs. Its author's binary cache is deliberately
# not trusted: either this machine builds the kernel, or CI builds it and
# pushes it to your own cache (settings.extraCaches).
{ inputs, ... }:
{
  flake.modules.nixos.kernel =
    { lib, pkgs, ... }:
    {
      nixpkgs.overlays = [ inputs.nix-cachyos-kernel.overlays.default ];

      # Needs an x86-64-v3 CPU (Haswell / Zen 1 or newer):
      #   /lib64/ld-linux-x86-64.so.2 --help | grep supported
      # Variants: linuxPackages-cachyos-bore-x86_64-v3, -latest-lto-x86_64-v3,
      # -latest-zen4 (Zen 4/5).
      boot.kernelPackages = pkgs.cachyosKernels.linuxPackages-cachyos-latest-x86_64-v3;

      # Low-latency sched_ext scheduler. If it fails, the kernel falls back to
      # its built-in scheduler. `scxctl` switches schedulers at runtime.
      services.scx-loader = {
        enable = true;
        config.default_sched = "scx_lavd";
      };

      # "fallback-kernel" boot entry: the default NixOS kernel from
      # cache.nixos.org, a different source and build in case a CachyOS
      # release breaks something.
      specialisation.fallback-kernel.configuration = {
        system.nixos.tags = [ "fallback-kernel" ];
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
