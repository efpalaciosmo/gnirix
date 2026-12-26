# The newest stock NixOS kernel. It comes prebuilt
# from cache.nixos.org with signed modules and the lockdown LSM, which
# modules/nixos/anticheat.nix relies on (it relinks only the boot image).
{
  flake.modules.nixos.kernel =
    { pkgs, ... }:
    {
      boot.kernelPackages = pkgs.linuxPackages_latest;
    };
}
