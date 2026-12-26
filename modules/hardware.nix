# Módulos de kernel y soporte de hardware equivalentes a los de Gniri.
#
# Gniri no añade módulos fuera del árbol del kernel: instala kernel-core,
# kernel-modules y kernel-modules-extra completos, todo el firmware
# redistribuible, carga `uinput` al arrancar y añade reglas udev para mandos,
# periféricos Logitech, OpenRGB, ratones con libratbag y llaves U2F.
# El kernel CachyOS ya trae todos los módulos del árbol, así que aquí solo
# hay que cargar los mismos y comprobar que existen.
{ config, lib, pkgs, ... }:
let
  kernel = config.boot.kernelPackages.kernel;

  # Los mismos módulos que exige el build de Gniri (validate-image.sh y
  # validate-hardware.py): si un kernel nuevo los perdiera, la generación
  # no se construye y el sistema sigue con la anterior.
  requiredModules = [ "uinput" "wacom" "amdgpu" "zram" "virtio_gpu" "virtio_console" ];
in
{
  # Steam Input y mandos virtuales (gniri-steam-input.conf).
  boot.kernelModules = [ "uinput" ];
  hardware.uinput.enable = true;

  # Discos y USB para cualquier equipo, no solo el tuyo (como la ISO de Gniri).
  boot.initrd.availableKernelModules = [
    "nvme" "xhci_pci" "ahci" "usb_storage" "usbhid" "sd_mod" "sdhci_pci"
    "virtio_pci" "virtio_blk" "virtio_scsi"
  ];

  # Firmware: linux-firmware, SOF, Intel/AMD/MediaTek/Realtek/Atheros/
  # Broadcom/NXP, la base regulatoria Wi-Fi y el microcódigo.
  hardware.enableRedistributableFirmware = true;
  hardware.wirelessRegulatoryDatabase = true;
  hardware.cpu.amd.updateMicrocode = lib.mkDefault true;
  hardware.cpu.intel.updateMicrocode = lib.mkDefault true;

  # Reglas udev de periféricos (steam-devices, solaar-udev, openrgb-udev-rules,
  # libratbag).
  hardware.steam-hardware.enable = true;
  hardware.logitech.wireless.enable = true;
  services.ratbagd.enable = true;
  services.udev.packages = [ pkgs.openrgb ];
  hardware.i2c.enable = true;   # OpenRGB accede a la RAM y la placa por I²C

  # Aceleración de vídeo Intel (intel-media-driver y oneVPL en Gniri).
  hardware.graphics.extraPackages = with pkgs; [ intel-media-driver vpl-gpu-rt ];

  system.checks = [
    (pkgs.runCommand "gniri-kernel-modules" { nativeBuildInputs = [ pkgs.kmod ]; } ''
      for m in ${lib.concatStringsSep " " requiredModules}; do
        modinfo -b ${kernel.modules} -k ${kernel.modDirVersion} "$m" > /dev/null \
          || { echo "Falta el módulo $m en ${kernel.name}" >&2; exit 1; }
      done
      touch $out
    '')
  ];
}
