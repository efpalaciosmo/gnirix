# gnirix

NixOS configuration for a general-purpose x86_64 desktop:

- **Desktop:** GNOME and Niri, both selectable from GDM.
- **Kernel:** CachyOS built for x86-64-v3 with the `scx_lavd` sched_ext
  scheduler, plus a fallback boot entry with the stock NixOS kernel.
- **Boot:** Secure Boot with your own keys (lanzaboote), LUKS2 full-disk
  encryption with optional TPM2 unlock, declarative partitioning (disko).
- **Dotfiles:** the `home` branch of
  [efpalaciosmo/dotfiles](https://github.com/efpalaciosmo/dotfiles), linked by
  Home Manager the way GNU Stow does.
- **Updates:** CI updates `flake.lock` weekly and commits it only after the
  full system builds and a VM test passes. The machine upgrades from this
  repository every Sunday and never reboots on its own.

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
modules/nixos/boot.nix       Secure Boot (lanzaboote)
modules/nixos/disko.nix      GPT, ESP, LUKS2, Btrfs subvolumes
modules/nixos/kernel.nix     CachyOS v3 kernel, scx_lavd, fallback kernel
modules/nixos/hardware.nix   kernel modules, firmware, udev rules
modules/nixos/v3.nix         opt-in x86-64-v3 builds of single packages
modules/nixos/nix.nix        Nix settings, nh, automatic upgrades
modules/nixos/base.nix       user, locale, networking
modules/nixos/services.nix   power, audio, zram, Podman, Flatpak
modules/nixos/desktop.nix    GDM, GNOME, Niri
modules/nixos/home-manager.nix
modules/home/dotfiles.nix    dotfiles from the `home` branch
.github/workflows/           CI and the weekly flake.lock update
```

Adding a feature means adding a file; nothing needs to be imported by hand.

## Where binaries come from

| What | Source |
| --- | --- |
| Everything except the items below | cache.nixos.org (official NixOS Hydra) |
| CachyOS kernel and its modules | built from source, by this machine or by CI |
| Packages added to `modules/nixos/v3.nix` | built from nixpkgs sources with `gcc.arch = x86-64-v3` |
| Fallback kernel | cache.nixos.org |

The CachyOS kernel derivation comes from
[xddxdd/nix-cachyos-kernel](https://github.com/xddxdd/nix-cachyos-kernel),
maintained by one person, which tracks CachyOS releases automatically. Its
author also offers a binary cache, but this configuration does not trust it:
the kernel is built with this flake's nixpkgs, from the pinned source. To
avoid building it on the machine, let CI push to your own Cachix cache and
add it to `settings.extraCaches` ([docs/ci.md](docs/ci.md)).

## Documentation

- [Installation](docs/install.md)
- [Secure Boot and TPM2 unlock](docs/secure-boot.md)
- [CI, updates and binary cache](docs/ci.md)

## Daily use

```sh
nh os switch          # build and switch, showing what changed
nh os boot            # stage for the next boot
nh os switch --update # update flake.lock locally, then switch
nix flake check       # what CI runs
nix fmt               # format all Nix files
```

Rolling back: pick an older generation in the boot menu, or run
`sudo nixos-rebuild switch --rollback`.

Oh My Zsh is installed by the dotfiles repository itself: run its
`scripts/install-zsh.sh` once.
