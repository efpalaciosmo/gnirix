# Installation

Try it in a VM first (UEFI firmware, 4 GiB RAM or more).

## 1. Check the CPU

The kernel needs x86-64-v3 (Intel Haswell, AMD Zen 1 or newer):

```sh
/lib64/ld-linux-x86-64.so.2 --help | grep supported
```

## 2. Prepare the repository

Boot the minimal NixOS ISO with Secure Boot **disabled** in the firmware, then:

```sh
sudo -i
nix-shell -p git
git clone https://github.com/efpalaciosmo/gnirix /tmp/gnirix
cd /tmp/gnirix
```

Edit `settings.nix`: `disk` (find it with `ls -l /dev/disk/by-id/`),
`username`, `hostName`, and `encrypt`.

## 3. Partition with disko

This **erases** the disk in `settings.disk`. It asks for the LUKS passphrase
when `encrypt = true`.

```sh
nix --experimental-features 'nix-command flakes' run \
  github:nix-community/disko/v1.13.0 -- --mode destroy,format,mount --flake .#gnirix
```

## 4. Hardware configuration

```sh
nixos-generate-config --no-filesystems --root /mnt --show-hardware-config \
  > hosts/desktop/hardware-configuration.nix
```

## 5. Install

```sh
nixos-install --flake .#gnirix --no-root-passwd
nixos-enter --root /mnt -c 'passwd efrain'
cp -r /tmp/gnirix /mnt/home/efrain/gnirix
nixos-enter --root /mnt -c 'chown -R efrain: /home/efrain/gnirix'
```

Without a binary cache in `settings.extraCaches`, `nixos-install` builds the
CachyOS kernel from source. Expect roughly 20 to 60 minutes depending on the
CPU.

Commit `hardware-configuration.nix` and `settings.nix` from
`~/gnirix` after the first boot, so that CI and automatic upgrades build the
same machine.

## 6. First boot

1. Log in and choose GNOME or Niri in GDM.
2. Enable Secure Boot: [secure-boot.md](secure-boot.md).
3. Optional: unlock the disk with the TPM2 chip (same document).
4. Optional: `flatpak remote-add --user --if-not-exists flathub
   https://dl.flathub.org/repo/flathub.flatpakrepo` and `sudo tailscale up`.
