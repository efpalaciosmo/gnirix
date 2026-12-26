# Easy Anti-Cheat Linux v2 requirements and the gnirix-check-anticheat report.
# The "signed by a well-known key" check cannot pass: lanzaboote signs with
# your own keys. BPF LSM is already in the NixOS default security.lsm.
{
  flake.modules.nixos.anticheat =
    { config, pkgs, ... }:
    let
      # NixOS signs modules but does not embed their certificates in the kernel
      # it boots, so module.sig_enforce and lockdown would reject every module.
      # This relinks the prebuilt kernel with them (no full kernel build).
      image = config.boot.kernelPackages.rebuildImage {
        inherit (config.system) modulesTree;
      };
    in
    {
      # Both $out/kernel and boot.json (what lanzaboote installs) are built as
      # "<kernel>/<kernelFile>", so a relative path reaches the relinked image.
      system.boot.loader.kernelFile = "../${baseNameOf "${image}"}/${config.boot.kernelPackages.kernel.target}";

      boot.kernelParams = [
        "lockdown=integrity"
        "sysctl.kernel.kexec_load_disabled=1"
        "intel_iommu=on"
        "iommu.passthrough=0"
        "module.sig_enforce=1"
      ];
      security.tpm2.enable = true;

      environment.systemPackages = with pkgs; [
        mokutil
        openssl
        sbsigntool
        tpm2-tools
        (writers.writePython3Bin "gnirix-check-anticheat" { doCheck = false; } (
          builtins.readFile ../../files/gnirix-check-anticheat
        ))
      ];

      # The Epic Games Launcher used for Fortnite ships as an AppImage.
      programs.appimage = {
        enable = true;
        binfmt = true;
      };
    };
}
