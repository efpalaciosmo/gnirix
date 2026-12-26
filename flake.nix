{
  description = "Gniri en NixOS: GNOME + Niri, kernel CachyOS v3, Secure Boot y tus dotfiles de la rama home";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Kernels CachyOS con caché binaria. La rama `release` solo avanza cuando
    # su Hydra ya compiló el kernel. No sobrescribas su nixpkgs.
    nix-cachyos-kernel.url = "github:xddxdd/nix-cachyos-kernel/release";

    # Secure Boot con tus propias claves.
    lanzaboote = {
      url = "github:nix-community/lanzaboote/v1.2.0";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Tus dotfiles tal cual, rama home. `nix flake update dotfiles` trae lo último.
    dotfiles = {
      url = "github:efpalaciosmo/dotfiles/home";
      flake = false;
    };

    # Gestor de archivos que usa tu config de Niri (Super+E y similares).
    luciole = {
      url = "github:noctalia-dev/luciole";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = inputs@{ nixpkgs, home-manager, lanzaboote, ... }:
    let
      user = import ./user.nix;
    in
    {
      nixosConfigurations.${user.hostName} = nixpkgs.lib.nixosSystem {
        specialArgs = { inherit inputs user; };
        modules = [
          ./hosts/desktop
          lanzaboote.nixosModules.lanzaboote
          ./modules/boot.nix
          ./modules/kernel.nix
          ./modules/hardware.nix
          ./modules/v3.nix
          ./modules/system.nix
          ./modules/desktop.nix
          home-manager.nixosModules.home-manager
          {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.backupFileExtension = "bak";
            home-manager.extraSpecialArgs = { inherit inputs user; };
            home-manager.users.${user.username} = import ./modules/home.nix;
          }
        ];
      };
    };
}
