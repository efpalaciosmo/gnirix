# gnirix

NixOS configuration for a general-purpose x86_64 desktop:

- **Desktop:** Niri only, greetd with Noctalia Greeter, Luciole.
- **Kernel:** the newest stock NixOS kernel, prebuilt and with signed modules.
- **Boot:** Secure Boot with your own keys (lanzaboote) and automatic boot
  assessment, LUKS2 full-disk encryption with optional TPM2 unlock,
  declarative partitioning (disko).
- **Storage:** Btrfs with `/home` snapshots (snapper), monthly scrub and
  balance.
- **Development:** in Distrobox; the host has no language runtimes or SDKs
  (python3 is there because the desktop scripts are written in it).
- **Dotfiles:** the `home` branch of
  [efpalaciosmo/dotfiles](https://github.com/efpalaciosmo/dotfiles), cloned on
  first login and linked by Home Manager. Edits apply without rebuilding.

## Versions and updates

Nothing names a version. `flake.lock` records the exact revision of each input
so that a build is reproducible; it is never edited by hand:

1. Every Saturday CI runs `nix flake update`, builds the system, boots it in a VM
   and commits the new lock file only if that passes.
2. Every Sunday at 10:00 (or at the next start) the machine builds this
   repository and stages it for the next boot. It never reboots on its own.
3. Flatpaks of your user update weekly.

To update whenever you want: `make update`.
`system.stateVersion` is not a pin: it records the release the machine was
installed with, so that existing data keeps its format.

## Layout

Every file under `modules/` is a [flake-parts](https://flake.parts) module,
loaded automatically by [import-tree](https://github.com/vic/import-tree).
Each one defines a single feature as `flake.modules.nixos.<name>` or
`flake.modules.homeManager.<name>`; the host imports all of them.

```
flake.nix                    inputs only
settings.nix                 user, host, disk, caches (edit before installing)
hosts/desktop/               stateVersion and hardware-configuration.nix
modules/hosts.nix            nixosConfigurations.<hostName>
modules/checks.nix           formatter, VM test, full system build
modules/nixos/boot.nix       Secure Boot (lanzaboote), boot assessment
modules/nixos/disko.nix      partitions, Btrfs subvolumes, snapshots, scrub
modules/nixos/kernel.nix     newest stock kernel
modules/nixos/anticheat.nix  Easy Anti-Cheat requirements and report
modules/nixos/security.nix   AppArmor, audit
modules/nixos/systemd.nix    userborn, resolved, oomd, D-Bus broker
modules/nixos/hardware.nix   kernel modules, firmware, udev rules
modules/nixos/nix.nix        Nix settings, nh, automatic upgrades
modules/nixos/base.nix       user, locale, git, networking, host tools
modules/nixos/services.nix   power, audio, Bluetooth, Podman, Flatpak
modules/nixos/tuning.nix     zram, BBR, ntsync, console
modules/nixos/firewall.nix   firewalld zones, SSH over Tailscale
modules/nixos/virtualization.nix  QEMU/KVM, libvirt, virt-manager
modules/nixos/desktop.nix    Niri, portals, fonts, media
modules/nixos/greeter.nix    greetd and Noctalia Greeter
modules/nixos/tools.nix      gnirix-* commands, Flatpak setup and updates
modules/nixos/home-manager.nix
modules/home/dotfiles.nix    dotfile links, Oh My Zsh, dark theme
files/                       desktop helper scripts and fallback niri config
.github/workflows/           CI and the weekly flake.lock update
```

Adding a feature means adding a file; nothing needs to be imported by hand.

## Security

NixOS does not ship an SELinux policy, so there is none. AppArmor, Landlock,
Yama, the BPF LSM, kernel lockdown (integrity) and audit are enabled. AppArmor
confines far fewer services than Fedora's SELinux policy does.

## Anti-cheat

`sudo gnirix-check-anticheat` reports the Easy Anti-Cheat Linux v2 checks.
Everything is configured except **Signed kernel**, which cannot pass: it
requires a distribution's well-known key and lanzaboote signs with yours.
Secure Boot, TPM 2.0 and IOMMU must also be enabled in the firmware. Whether
Fortnite starts has not been tested. Each kernel update relinks the boot image
to embed the module certificates, which takes a few minutes where it is built.

## Firewall

Incoming ports, on the default network and on Tailscale: Steam, LocalSend,
Sunshine and qBittorrent (`modules/nixos/firewall.nix`).

## Documentation

- [Installation](docs/install.md)
- [Secure Boot and TPM2 unlock](docs/secure-boot.md)
- [CI, updates and binary cache](docs/ci.md)

## Daily use

Run `make` (or `make help`) in this repository:

| Command | What it does |
| --- | --- |
| `make switch` | Apply the configuration as it is now |
| `make update` | Latest versions, Flatpaks included; commits and pushes `flake.lock` |
| `make rollback` | Return to the previous generation |
| `make check` | What CI runs |
| `make hardware` | Regenerate `hardware-configuration.nix` |

`snapper -c home list` shows the snapshots of `/home`.

Older generations are also listed in the boot menu.

Disko partitions only during installation. Changing the layout in
`modules/nixos/disko.nix` later changes the mount table, not the disk: create
the new subvolume by hand before switching.
