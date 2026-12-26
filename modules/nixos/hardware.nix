# Kernel modules, firmware and udev rules for a general-purpose x86_64
# desktop, independent of the build machine. Only in-tree kernel modules are
# used; out-of-tree ones go in boot.extraModulePackages via
# config.boot.kernelPackages.<name> so they build against the running kernel.
{
  flake.modules.nixos.hardware =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      kernel = config.boot.kernelPackages.kernel;

      # A generation fails to build if its kernel lacks any of these, so a
      # kernel update that drops one never becomes bootable.
      requiredModules = [
        "uinput"
        "wacom"
        "amdgpu"
        "zram"
        "virtio_gpu"
        "virtio_console"
        "ntsync"
        "tcp_bbr"
      ];
    in
    {
      # Steam Input and virtual controllers.
      hardware.uinput.enable = true;

      # Storage and USB controllers for any machine or VM.
      boot.initrd.availableKernelModules = [
        "nvme"
        "xhci_pci"
        "ahci"
        "usb_storage"
        "usbhid"
        "sd_mod"
        "sdhci_pci"
        "virtio_pci"
        "virtio_blk"
        "virtio_scsi"
      ];

      # linux-firmware, SOF audio, the Wi-Fi regulatory database and microcode.
      hardware.enableRedistributableFirmware = true;
      hardware.wirelessRegulatoryDatabase = true;
      hardware.cpu.amd.updateMicrocode = lib.mkDefault true;
      hardware.cpu.intel.updateMicrocode = lib.mkDefault true;

      # Peripherals: Steam controllers, Logitech receivers, OpenRGB (needs
      # I2C) and gaming mice (libratbag).
      hardware.steam-hardware.enable = true;
      hardware.i2c.enable = true;
      services.ratbagd.enable = true;
      services.udev.packages = [
        # Logitech Unifying/Bolt rules taken straight from Solaar's source, so
        # the rules do not depend on Solaar's Python build succeeding.
        (pkgs.runCommand "logitech-udev-rules" { } ''
          install -Dm444 -t $out/lib/udev/rules.d \
            ${pkgs.solaar.src}/rules.d-uinput/42-logitech-unify-permissions.rules
        '')
        (pkgs.runCommand "openrgb-udev-rules" { } ''
          install -Dm444 -t $out/lib/udev/rules.d ${pkgs.openrgb}/lib/udev/rules.d/*.rules
        '')
      ];

      hardware.graphics = {
        enable = true;
        extraPackages = with pkgs; [
          intel-media-driver
          vpl-gpu-rt
        ];
      };
      hardware.bluetooth.enable = true;

      system.checks = [
        (pkgs.runCommand "kernel-modules" { nativeBuildInputs = [ pkgs.kmod ]; } ''
          for m in ${lib.concatStringsSep " " requiredModules}; do
            modinfo -b ${kernel.modules} -k ${kernel.modDirVersion} "$m" > /dev/null \
              || { echo "Missing kernel module $m in ${kernel.name}" >&2; exit 1; }
          done
          touch $out
        '')
      ];
    };
}
