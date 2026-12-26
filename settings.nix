# Machine and user settings. Edit before installing.
{
  username = "efpalaciosmo";
  fullName = "Efrain Palacios Mosquera";
  email = "efpalaciosmo@unal.edu.co";
  hostName = "gnirix";
  timeZone = "America/Bogota";

  # Install target, wiped by disko. Prefer a stable /dev/disk/by-id/ path.
  disk = "/dev/nvme0n1";
  # LUKS2 full-disk encryption (unlock with a passphrase, optionally TPM2).
  encrypt = true;

  # Where automatic upgrades pull from. Only commits that passed CI land on
  # main, so the machine never upgrades to an untested flake.lock.
  upgradeFlake = "github:efpalaciosmo/gnirix";

  # Home Manager links to this checkout, so edits apply without rebuilding.
  dotfiles = {
    repository = "https://github.com/efpalaciosmo/dotfiles";
    branch = "home";
    directory = "Projects/dotfiles_home"; # relative to the home directory
  };

  # Binary caches trusted in addition to cache.nixos.org, e.g. the Cachix
  # cache that CI pushes to (see docs/ci.md).
  extraCaches = [
    # { url = "https://NAME.cachix.org"; key = "NAME.cachix.org-1:..."; }
  ];
}
