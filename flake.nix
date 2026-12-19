{
  description = "My custom installation of NixOS";

  inputs = {
    # Use stable branch by default
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.05";
    # Unstable for specific packages
    nixpkgs-unstable.url = "github:nixos/nixpkgs/nixos-unstable";

    home-manager = {
      url = "github:nix-community/home-manager/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake";
      inputs = {
        # IMPORTANT: we're using "libgbm" and is only available in unstable so ensure
        # to have it up-to-date or simply don't specify the nixpkgs input
        nixpkgs.follows = "nixpkgs";
        home-manager.follows = "home-manager";
      };
    };

    caelestia-shell = {
      url = "github:caelestia-dots/shell";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    sysc-greet = {
      url = "github:Nomadcxx/sysc-greet";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nixvim = {
      url = "github:nix-community/nixvim";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # brings its own nixpkgs instance with cudaSupport; do NOT make it follow ours,
    # or the CUDA binary caches (keyed by store hashes) won't match anymore
    llama-cpp.url = "github:ggml-org/llama.cpp";
  };

  outputs = {
    self,
    nixpkgs,
    nixpkgs-unstable,
    home-manager,
    zen-browser,
    caelestia-shell,
    sysc-greet,
    nixvim,
    ... }@inputs:
    let
      system = "x86_64-linux";
      username = "aleh";
      pkgs-unstable = import nixpkgs-unstable {
        inherit system;
        config.allowUnfree = true;
      };
    in
    {
      nixosConfigurations.nixos = nixpkgs.lib.nixosSystem {
        inherit system;
        specialArgs = { inherit inputs self; enableNvidia = true; hostname = "nixos"; };
        modules = [
          ./configuration.nix
          home-manager.nixosModules.home-manager
          ({ config, ... }: {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.users.${username} = import ./home.nix;

            home-manager.extraSpecialArgs = { inherit username inputs self caelestia-shell nixvim pkgs-unstable; hostname = config.networking.hostName; };
          })
          sysc-greet.nixosModules.default
        ];
      };

      nixosConfigurations.nixos-intel = nixpkgs.lib.nixosSystem {
        inherit system;
        specialArgs = { inherit inputs self; enableNvidia = false; hostname = "nixos-intel"; };
        modules = [
          ./configuration.nix
          home-manager.nixosModules.home-manager
          ({ config, ... }: {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.users.${username} = import ./home.nix;

            home-manager.extraSpecialArgs = { inherit username inputs self caelestia-shell nixvim pkgs-unstable; hostname = config.networking.hostName; };
          })
          sysc-greet.nixosModules.default
        ];
      };
    };
}
