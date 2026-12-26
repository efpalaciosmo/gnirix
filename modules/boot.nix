# Arranque con Secure Boot propio, firmado por lanzaboote.
#
# Gniri usa la cadena de Fedora (shim, GRUB y kernel firmados por Microsoft y
# Fedora). En NixOS no hay kernel firmado por terceros, así que lanzaboote
# firma cada generación con tus propias claves. El kernel CachyOS se firma
# igual que cualquier otro.
#
# Primer arranque (ver README):
#   1. Se instala sin firmar. Al arrancar, un servicio crea tus claves en
#      /var/lib/sbctl y vuelve a firmar todo en /boot.
#   2. Pon el firmware en Setup Mode y reinicia: systemd-boot inscribe tus
#      claves junto con las de Microsoft y desde ahí Secure Boot queda activo.
{ lib, pkgs, ... }:
{
  # lanzaboote reemplaza el instalador de systemd-boot (sigue siendo
  # systemd-boot el que arranca).
  boot.loader.systemd-boot.enable = lib.mkForce false;
  boot.loader.systemd-boot.configurationLimit = 10;   # generaciones en el menú
  boot.loader.efi.canTouchEfiVariables = true;

  boot.lanzaboote = {
    enable = true;
    pkiBundle = "/var/lib/sbctl";

    # Crea las claves en el primer arranque si no existen.
    autoGenerateKeys.enable = true;

    # Deja listas las claves para que systemd-boot las inscriba en el
    # siguiente arranque. Incluye las de Microsoft (por defecto): algunas
    # GPU y tarjetas de red traen Option ROMs firmadas por Microsoft y sin
    # ellas el equipo podría no mostrar imagen.
    # No reinicia solo, igual que Gniri nunca reinicia por su cuenta.
    autoEnrollKeys.enable = true;
  };

  # Para comprobar el estado: `sbctl status` y `sudo sbctl verify`.
  environment.systemPackages = [ pkgs.sbctl ];

  # fwupd no usa shim en NixOS.
  services.fwupd.uefiCapsuleSettings.DisableShimForSecureBoot = true;
}
