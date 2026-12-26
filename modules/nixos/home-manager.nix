# Home Manager as a NixOS module, with every module in modules/home.
{ inputs, config, ... }:
let
  homeModules = config.flake.modules.homeManager;
in
{
  flake.modules.nixos.home-manager =
    { settings, ... }:
    {
      imports = [ inputs.home-manager.nixosModules.home-manager ];

      home-manager = {
        useGlobalPkgs = true;
        useUserPackages = true;
        backupFileExtension = "bak";
        extraSpecialArgs = { inherit inputs settings; };
        users.${settings.username}.imports = builtins.attrValues homeModules;
      };

      # /bin and /usr/bin resolve from PATH, for scripts with Fedora paths.
      services.envfs.enable = true;
    };
}
