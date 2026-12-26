# Power, storage health, audio, Bluetooth, containers, Flatpak and VM
# guest support.
{
  flake.modules.nixos.services = {
    services.fwupd.enable = true;
    services.smartd.enable = true;
    # Btrfs already discards asynchronously; the weekly batch TRIM is slow.
    services.fstrim.enable = false;
    services.tuned.enable = true;
    services.power-profiles-daemon.enable = false; # tuned provides the PPD API
    services.blueman.enable = true;
    services.usbmuxd.enable = true;

    services.pulseaudio.enable = false;
    security.rtkit.enable = true;
    services.pipewire = {
      enable = true;
      alsa.enable = true;
      pulse.enable = true;
      wireplumber.enable = true;
    };

    virtualisation.podman = {
      enable = true;
      dockerCompat = true;
    };
    services.flatpak.enable = true;

    # Guest agents, so the same configuration runs well in a VM.
    services.qemuGuest.enable = true;
    services.spice-vdagentd.enable = true;
  };
}
