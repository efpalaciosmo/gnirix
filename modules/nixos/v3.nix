# Selective x86-64-v3 packages. cache.nixos.org only has baseline x86-64, so
# everything here is built locally (or by CI) on every version change. Use
# it for compute-heavy leaf packages; rebuilding a base library (glibc, a
# system-wide BLAS) rebuilds everything that depends on it.
{ inputs, ... }:
{
  flake.modules.nixos.v3 =
    { pkgs, ... }:
    let
      v3 = import inputs.nixpkgs {
        localSystem = {
          system = "x86_64-linux";
          gcc.arch = "x86-64-v3";
          gcc.tune = "generic";
        };
        config.allowUnfree = true;
      };
    in
    {
      # Lets the daemon build derivations that request gcc.arch = x86-64-v3.
      nix.settings.system-features = [
        "nixos-test"
        "benchmark"
        "big-parallel"
        "kvm"
        "gccarch-x86-64-v3"
      ];

      nixpkgs.overlays = [
        (final: prev: {
          octave-v3 = v3.octave;
          ffmpeg-v3 = v3.ffmpeg;
        })
      ];

      # Uncomment to install them (the first build takes a while):
      # environment.systemPackages = [ pkgs.octave-v3 pkgs.ffmpeg-v3 ];
    };
}
