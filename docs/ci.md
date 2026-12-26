# CI, updates and binary cache

## What runs

- **CI** (`.github/workflows/ci.yml`, on every push and pull request):
  `nix flake check`, which checks formatting, builds the complete system
  (plus the required-kernel-modules check) and boots
  the desktop in a VM test.
- **Update flake.lock** (`.github/workflows/update-flake-lock.yml`, Saturdays
  06:00 UTC, or by hand from the Actions tab): runs `nix flake update`, then
  the same checks, and commits the new `flake.lock` to `main` only if they
  pass.
- **The machine** (`system.autoUpgrade` in `modules/nixos/nix.nix`): every
  Sunday at 10:00 it builds `settings.upgradeFlake` and stages it for the next
  boot. It never reboots.

Run "Update flake.lock" once by hand after creating the repository: it
creates the first `flake.lock`.

Automatic upgrades fetch the repository without credentials, so it has to be
public, or the machine needs a GitHub token in `nix.settings.access-tokens`.

## Your own binary cache (optional)

Everything in the default configuration is in cache.nixos.org, so this is
only worth it once you enable x86-64-v3 packages in `modules/nixos/v3.nix`,
which are compiled locally. To have CI build them and the machine download
them:

1. Create a cache on [cachix.org](https://www.cachix.org) and an auth token
   for it.
2. In the repository settings, add the variable `CACHIX_CACHE` (the cache
   name) and the secret `CACHIX_AUTH_TOKEN`.
3. Add the cache to `settings.nix`:

   ```nix
   extraCaches = [
     { url = "https://NAME.cachix.org"; key = "NAME.cachix.org-1:..."; }
   ];
   ```

CI then pushes every path it builds, signed by your cache's key.
