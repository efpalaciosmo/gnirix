# Nix itself: flakes, binary caches, garbage collection and upgrades.
{
  flake.modules.nixos.nix =
    { settings, ... }:
    {
      nix.settings = {
        experimental-features = [
          "nix-command"
          "flakes"
        ];
        auto-optimise-store = true;
        trusted-users = [ "root" ];
        substituters = map (c: c.url) settings.extraCaches;
        trusted-public-keys = map (c: c.key) settings.extraCaches;
      };
      nixpkgs.config.allowUnfree = true;

      # `nh os switch`, `nh os boot` with a diff of what changes; also cleans
      # old generations.
      programs.nh = {
        enable = true;
        flake = "/home/${settings.username}/Projects/gnirix";
        clean = {
          enable = true;
          extraArgs = "--keep-since 30d --keep 10";
        };
      };

      # Let interactive work take precedence over the scheduled upgrade.
      nix.daemonCPUSchedPolicy = "idle";
      nix.daemonIOSchedClass = "idle";

      # Weekly upgrade from the repository: stages the new generation for the
      # next boot (Sunday 10:00, up to 30 min random delay, catches up if the
      # machine was off) and never reboots. flake.lock is only updated by CI.
      system.autoUpgrade = {
        enable = true;
        flake = "${settings.upgradeFlake}#${settings.hostName}";
        operation = "boot";
        dates = "Sun 10:00";
        randomizedDelaySec = "30min";
        persistent = true;
        allowReboot = false;
      };
    };
}
