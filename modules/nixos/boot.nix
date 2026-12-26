# Secure Boot with your own keys, signed by lanzaboote. Every generation,
# kernel and initrd included, is signed as a unified image. Setup steps are
# in docs/secure-boot.md.
{ inputs, ... }:
{
  flake.modules.nixos.boot =
    { lib, pkgs, ... }:
    {
      imports = [ inputs.lanzaboote.nixosModules.lanzaboote ];

      # lanzaboote replaces the systemd-boot installer; systemd-boot still boots.
      boot.loader.systemd-boot.enable = lib.mkForce false;
      boot.loader.systemd-boot.configurationLimit = 10;
      boot.loader.efi.canTouchEfiVariables = true;

      boot.lanzaboote = {
        enable = true;
        pkiBundle = "/var/lib/sbctl";

        # Create the keys on first boot if they do not exist.
        autoGenerateKeys.enable = true;

        # Stage the keys for systemd-boot to enroll on the next boot while the
        # firmware is in Setup Mode. Microsoft keys are kept (the default) so
        # GPU and NIC option ROMs signed by Microsoft still load. No automatic
        # reboot.
        autoEnrollKeys.enable = true;
      };

      # The lanzaboote tool and its UEFI stub as packaged in nixpkgs, so they
      # come prebuilt from cache.nixos.org instead of being compiled from the
      # lanzaboote flake (same 1.2.0 release).
      boot.lanzaboote.package = pkgs.lanzaboote-tool;

      environment.systemPackages = [ pkgs.sbctl ];

      # NixOS has no shim.
      services.fwupd.uefiCapsuleSettings.DisableShimForSecureBoot = true;
    };
}
