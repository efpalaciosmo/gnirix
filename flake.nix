{
  description = "NixOS desktop: GNOME and Niri, CachyOS x86-64-v3 kernel, Secure Boot and declarative dotfiles";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    # Flake structure: every file under ./modules is a flake-parts module.
    flake-parts = {
      url = "github:hercules-ci/flake-parts";
      inputs.nixpkgs-lib.follows = "nixpkgs";
    };
    import-tree.url = "github:vic/import-tree";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Declarative partitioning (GPT, LUKS2, Btrfs subvolumes).
    disko = {
      url = "github:nix-community/disko/v1.13.0";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Secure Boot with your own keys.
    lanzaboote = {
      url = "github:nix-community/lanzaboote/v1.2.0";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # CachyOS kernel derivations. Built against this flake's nixpkgs (see
    # modules/nixos/kernel.nix); no third-party binary cache is trusted.
    nix-cachyos-kernel.url = "github:xddxdd/nix-cachyos-kernel/release";

    dotfiles = {
      url = "github:efpalaciosmo/dotfiles/home";
      flake = false;
    };

    luciole = {
      url = "github:noctalia-dev/luciole";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    inputs:
    inputs.flake-parts.lib.mkFlake { inherit inputs; } {
      systems = [ "x86_64-linux" ];
      imports = [
        inputs.flake-parts.flakeModules.modules
        (inputs.import-tree ./modules)
      ];
    };
}
