# Disk layout: GPT with a 1 GiB ESP and the rest as Btrfs, optionally inside
# LUKS2. Subvolumes keep / , /home, /nix and /var/log apart so each can be
# snapshotted or rolled back on its own.
{ inputs, ... }:
{
  flake.modules.nixos.disko =
    { lib, settings, ... }:
    let
      mount = mountpoint: {
        inherit mountpoint;
        mountOptions = [
          "compress=zstd"
          "noatime"
        ];
      };
      btrfs = {
        type = "btrfs";
        extraArgs = [ "-f" ];
        subvolumes = {
          "@root" = mount "/";
          "@home" = mount "/home";
          "@nix" = mount "/nix";
          "@log" = mount "/var/log";
        };
      };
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
    };
}
