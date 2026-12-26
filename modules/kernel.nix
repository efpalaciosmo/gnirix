# Kernel CachyOS compilado para x86-64-v3, scx_lavd y un LTS de respaldo.
{ config, lib, pkgs, inputs, ... }:
{
  # `pinned` usa el mismo nixpkgs con que se compiló la caché: el kernel se
  # descarga en vez de compilarse.
  nixpkgs.overlays = [ inputs.nix-cachyos-kernel.overlays.pinned ];

  nix.settings = {
    substituters = [ "https://cache.lantian.pub/lantian" ];
    trusted-public-keys = [ "lantian:WVGO7vsRMSEN+h7Lp7kv6SAmrkEXgUGbbXm7jMDjBuQ=" ];
  };

  # Requiere CPU con x86-64-v3 (Haswell / Zen 1 o posterior):
  #   /lib64/ld-linux-x86-64.so.2 --help | grep supported
  # Otras opciones: linuxPackages-cachyos-bore-x86_64-v3, -latest-lto-x86_64-v3,
  # -latest-zen4 (Zen 4/5).
  boot.kernelPackages = pkgs.cachyosKernels.linuxPackages-cachyos-latest-x86_64-v3;

  # Planificador sched_ext de baja latencia (el que CachyOS usa en escritorio).
  # Si falla, el kernel vuelve solo a su planificador.
  # `scxctl` cambia de planificador en caliente.
  services.scx-loader = {
    enable = true;
    config.default_sched = "scx_lavd";
  };

  # Entrada "lts" en el menú de arranque: rama de kernel distinta, por si una
  # versión nueva rompe algo.
  specialisation.lts.configuration = {
    boot.kernelPackages = lib.mkForce pkgs.cachyosKernels.linuxPackages-cachyos-lts-x86_64-v3;
  };

  boot.kernelParams = [ "transparent_hugepage=madvise" ];
  boot.kernel.sysctl = {
    "vm.swappiness" = 100;      # solo zram: conviene usarla pronto
    "vm.page-cluster" = 0;
    "kernel.split_lock_mitigate" = 0;
  };
}
