# The machine: every NixOS feature module plus the host's hardware.
{ inputs, config, ... }:
let
  settings = import ../settings.nix;
in
{
  flake.nixosConfigurations.${settings.hostName} = inputs.nixpkgs.lib.nixosSystem {
    specialArgs = { inherit inputs settings; };
    modules = builtins.attrValues config.flake.modules.nixos ++ [ ../hosts/desktop ];
  };
}
