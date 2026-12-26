# x86-64-v3 selectivo. La caché oficial de NixOS solo tiene x86-64 base, así
# que todo lo que pongas aquí se compila en tu máquina (y en cada cambio de su
# versión). Elige paquetes "hoja" con cómputo pesado; si recompilas una
# biblioteca base (glibc, openblas en el sistema) se recompila todo lo que
# depende de ella.
{ config, lib, inputs, ... }:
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
  # Permite al daemon construir derivaciones que piden gcc.arch = x86-64-v3.
  nix.settings.system-features = [ "nixos-test" "benchmark" "big-parallel" "kvm" "gccarch-x86-64-v3" ];

  nixpkgs.overlays = [
    (final: prev: {
      # Ejemplo: Octave y FFmpeg compilados para v3. Quita o añade a gusto.
      octave-v3 = v3.octave;
      ffmpeg-v3 = v3.ffmpeg;
    })
  ];

  # Descomenta para instalarlos (la primera vez compila un buen rato):
  # environment.systemPackages = [ pkgs.octave-v3 pkgs.ffmpeg-v3 ];
}
