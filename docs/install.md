# Installation

Try it in a VM first (UEFI firmware, 4 GiB RAM or more).

## 1. Prepare the repository

Boot the minimal NixOS ISO with Secure Boot **disabled** in the firmware, then:

```sh
sudo -i
nix-shell -p git
git clone https://github.com/efpalaciosmo/gnirix /tmp/gnirix
cd /tmp/gnirix
```

Edit `settings.nix`: `disk` (find it with `ls -l /dev/disk/by-id/`),
`username`, `hostName`, and `encrypt`. On a board other than the one named in
`hosts/desktop/default.nix`, remove its `boot.kernelParams`.

## 2. Partition with disko

This **erases** the disk in `settings.disk`. It asks for the LUKS passphrase
when `encrypt = true`.

```sh
nix --experimental-features 'nix-command flakes' run \
  github:nix-community/disko -- --mode destroy,format,mount --flake .#gnirix
```

## 3. Hardware configuration

The repository already holds the configuration of the Gigabyte B850M desktop;
skip this step on that machine. On any other one:

```sh
nixos-generate-config --no-filesystems --root /mnt --show-hardware-config \
  > hosts/desktop/hardware-configuration.nix
```

A virtual machine is useful to try the installation (set `disk = "/dev/vda"`),
but its hardware configuration describes virtual hardware: do not commit it.

## 4. Install

```sh
nixos-install --flake .#gnirix --no-root-passwd
nixos-enter --root /mnt -c 'passwd efpalaciosmo'
mkdir -p /mnt/home/efpalaciosmo/Projects
cp -r /tmp/gnirix /mnt/home/efpalaciosmo/Projects/gnirix
nixos-enter --root /mnt -c 'chown -R efpalaciosmo: /home/efpalaciosmo/Projects'
```

Commit any change to `hardware-configuration.nix` or `settings.nix` from
`~/Projects/gnirix` after the first boot, so that CI and automatic upgrades build the
same machine.

## 5. First boot

1. Log in at the Noctalia Greeter.
2. The first login clones the dotfiles; log out and in once it has finished
   (`systemctl --user status dotfiles-clone`).
3. Enable Secure Boot: [secure-boot.md](secure-boot.md).
4. Optional: unlock the disk with the TPM2 chip (same document).
5. Optional: `sudo tailscale up`. Flathub is configured automatically.
