{ ... }:
{
  imports = [ ./hardware-configuration.nix ];

  # Primera versión de NixOS con la que se instala esta máquina. No la subas
  # al actualizar.
  system.stateVersion = "26.11";
}
