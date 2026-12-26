# PLACEHOLDER. Replace with the output of
#   nixos-generate-config --no-filesystems --root /mnt
# File systems are declared by disko (modules/nixos/disko.nix).
{ lib, modulesPath, ... }:
{
  imports = [ (modulesPath + "/installer/scan/not-detected.nix") ];

  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
}
