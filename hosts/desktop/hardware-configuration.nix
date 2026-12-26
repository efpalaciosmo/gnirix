# Generated with nixos-generate-config --no-filesystems for the Gigabyte B850M
# desktop. File systems are declared by disko (modules/nixos/disko.nix).
# Regenerate on the installed system with `make hardware`.
{ lib, ... }:
{
  boot.initrd.availableKernelModules = [
    "xhci_pci"
    "ahci"
    "nvme"
    "usbhid"
  ];
  boot.initrd.kernelModules = [ ];
  boot.kernelModules = [ "kvm-amd" ];
  boot.extraModulePackages = [ ];

  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
}
