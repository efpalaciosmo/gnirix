# Disk layout and Btrfs upkeep: GPT with a 1 GiB ESP and the rest as Btrfs,
# optionally inside LUKS2. disko partitions only at install time; afterwards
# this only generates the mount table.
#
# NixOS generations already roll back the system, so unlike openSUSE the root
# is not snapshotted: snapper keeps a timeline of /home, and bulky or
# disposable data lives in its own subvolumes, outside the snapshots.
{ inputs, ... }:
{
  flake.modules.nixos.disko =
    {
      lib,
      pkgs,
      settings,
      ...
    }:
    let
      mount = mountpoint: {
        inherit mountpoint;
        mountOptions = [
          "compress=zstd:1"
          "noatime"
          "discard=async"
        ];
      };
      btrfs = {
        type = "btrfs";
        extraArgs = [ "-f" ];
        subvolumes = {
          "@root" = mount "/";
          "@home" = mount "/home";
          "@home-snapshots" = mount "/home/.snapshots";
          "@nix" = mount "/nix";
          "@log" = mount "/var/log";
          "@cache" = mount "/var/cache";
          "@vm-images" = mount "/var/lib/libvirt/images";
        };
      };
      home = "/home/${settings.username}";
      own = "${settings.username} users -";
    in
    {
      imports = [ inputs.disko.nixosModules.disko ];

      disko.devices.disk.main = {
        type = "disk";
        device = settings.disk;
        content = {
          type = "gpt";
          partitions = {
            ESP = {
              size = "1G";
              type = "EF00";
              content = {
                type = "filesystem";
                format = "vfat";
                mountpoint = "/boot";
                mountOptions = [ "umask=0077" ];
              };
            };
            root = {
              size = "100%";
              content =
                if settings.encrypt then
                  {
                    type = "luks";
                    name = "cryptroot";
                    settings = {
                      allowDiscards = true;
                      # Unlocks with an enrolled TPM2 key when present,
                      # otherwise asks for the passphrase.
                      crypttabExtraOpts = [ "tpm2-device=auto" ];
                    };
                    content = btrfs;
                  }
                else
                  btrfs;
            };
          };
        };
      };

      # TPM2 unlocking (the initrd is systemd-based).
      security.tpm2.enable = lib.mkDefault true;

      # Restore files with `snapper -c home list` and `undochange`. Snapshots
      # are not a backup: they live on the same disk.
      services.snapper = {
        persistentTimer = true;
        configs.home = {
          SUBVOLUME = "/home";
          ALLOW_USERS = [ settings.username ];
          TIMELINE_CREATE = true;
          TIMELINE_CLEANUP = true;
          TIMELINE_LIMIT_HOURLY = 10;
          TIMELINE_LIMIT_DAILY = 7;
          TIMELINE_LIMIT_WEEKLY = 4;
          TIMELINE_LIMIT_MONTHLY = 3;
          TIMELINE_LIMIT_YEARLY = 0;
        };
      };

      # `v` creates a subvolume when the directory does not exist yet.
      systemd.tmpfiles.rules = [
        "d ${home}/.local 0755 ${own}"
        "d ${home}/.local/share 0755 ${own}"
        "d ${home}/.var 0755 ${own}"
        "d ${home}/.var/app 0755 ${own}"
        "v ${home}/.cache 0700 ${own}"
        "v ${home}/.local/share/containers 0700 ${own}"
        "v ${home}/.var/app/com.valvesoftware.Steam 0755 ${own}"
        # Disk images fragment badly with copy-on-write.
        "h /var/lib/libvirt/images - - - - +C"
      ];

      # Monthly checksum verification, and a filtered balance that returns
      # half-empty chunks (as openSUSE's btrfsmaintenance does).
      services.btrfs.autoScrub = {
        enable = true;
        interval = "monthly";
        fileSystems = [ "/" ];
      };
      systemd.services.btrfs-balance = {
        description = "Reclaim half-empty Btrfs chunks";
        serviceConfig = {
          Type = "oneshot";
          ExecStart = "${pkgs.btrfs-progs}/bin/btrfs balance start -dusage=50 -musage=30 /";
          Nice = 19;
          IOSchedulingClass = "idle";
        };
      };
      systemd.timers.btrfs-balance = {
        wantedBy = [ "timers.target" ];
        timerConfig = {
          OnCalendar = "monthly";
          Persistent = true;
        };
      };
    };
}
