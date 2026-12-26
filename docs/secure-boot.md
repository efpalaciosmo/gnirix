# Secure Boot and TPM2 unlock

lanzaboote signs every generation with keys that only exist on this machine,
in `/var/lib/sbctl`. Microsoft's keys are enrolled alongside them so that GPU
and network card option ROMs signed by Microsoft still load.

## Enable Secure Boot

A firmware with Secure Boot enabled and factory keys (as Fedora uses it) does
not boot the installer or accept these keys: disable it first, as below.

1. Install with Secure Boot disabled. On first boot a service creates the keys
   and re-signs everything in `/boot`. Check it:

   ```sh
   sudo sbctl verify   # unsigned kernel-*.efi files are expected
   ```

2. Reboot into the firmware setup, enable Secure Boot and choose
   **Reset to Setup Mode** (or erase the Platform Key). Do **not** use
   "Clear all Secure Boot keys", which also deletes the revocation list (dbx).
3. Boot NixOS. systemd-boot enrolls the keys during that boot.
4. Check:

   ```sh
   sbctl status        # Secure Boot: ✓ Enabled
   bootctl status
   ```

Back up `/var/lib/sbctl` somewhere safe. Without those keys a reinstall needs
the firmware in Setup Mode again.

## TPM2 disk unlock (optional)

Only after Secure Boot is enabled, so the key is bound to your own boot chain
(PCR 7):

```sh
sudo systemd-cryptenroll --tpm2-device=auto --tpm2-pcrs=7 \
  /dev/disk/by-partlabel/disk-main-root
```

The passphrase keeps working as a fallback. Re-enroll after changing Secure
Boot keys or firmware settings that affect PCR 7.

## Firmware updates

`fwupd` is enabled. UEFI capsule updates may need the fwupd EFI binary signed
with your key (`sbctl sign`); if a capsule update fails, update the firmware
with the vendor's tool instead.
