{ ... }:
{
  imports = [ ./hardware-configuration.nix ];

  # Gigabyte B850M AORUS ELITE WIFI6E ICE, BIOS F6 (07/31/2025): a GPIO ends
  # suspend after 3 s, and an onboard USB controller stalls boot for 5 s.
  # Re-evaluate after a BIOS update; remove on any other board.
  boot.kernelParams = [
    "gpiolib_acpi.ignore_wake=AMDI0030:00@3"
    "usbcore.quirks=048d:5711:i"
  ];

  # NixOS release this machine was first installed with. Do not change it
  # when upgrading.
  system.stateVersion = "26.11";
}
