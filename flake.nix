{
  description = "Root flake for NixOS, Nix shells and Home Manager";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.05";
    flake-utils.url = "github:numtide/flake-utils";
    unstable.url = "github:nixos/nixpkgs/nixos-unstable";
    nixos-hardware.url = "github:NixOS/nixos-hardware/master";
    nixos-generators = {
      url = "github:nix-community/nixos-generators";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    home-manager = {
      inputs.nixpkgs.follows = "nixpkgs";
    };
    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    ghostty.url = "github:ghostty-org/ghostty";
    nixgl.url = "github:nix-community/nixGL";
    nixos-raspberry = {
      url = "github:nvmd/nixos-raspberrypi";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    llm-agents.url = "github:numtide/llm-agents.nix";
    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = {
    home-manager,
    flake-utils,
    nixpkgs,
    self,
    unstable,
    ghostty,
    nixos-hardware,
    nixos-generators,
    nixgl,
    disko,
    nixos-raspberry,
    llm-agents,
    sops-nix,
  }: let
    user = builtins.getEnv "USER";
  in let
    per-system = flake-utils.lib.eachDefaultSystem (
      system: let
        stable-pkgs = nixpkgs.legacyPackages.${system};
        nixgl-pkgs = import nixgl {pkgs = pkgs;};
        pkgs = import unstable {
          system = stable-pkgs.stdenv.hostPlatform.system;
          config.allowUnfree = true;
        };
        devShells = import ./src/nix/shells/main.nix {
          inherit disko llm-agents nixpkgs pkgs;
        };
        nixos-systems = import ./src/nix/systems.nix {
          inherit pkgs stable-pkgs nixos-generators system nixpkgs;
        };
      in {
        inherit devShells;
        packages =
          {
            homeConfigurations."${user}" = home-manager.lib.homeManagerConfiguration {
              inherit pkgs;
              modules = [./src/nix/home-manager/home.nix];
              extraSpecialArgs = {
                inherit disko ghostty llm-agents nixgl-pkgs nixpkgs pkgs;
                unstable-pkgs = pkgs;
              };
            };
            check = pkgs.writeShellApplication {
              name = "check-environment";
              runtimeInputs = [pkgs.statix];
              text = "statix check src";
            };
          }
          // nixos-systems;
      }
    );
  in
    per-system
    // {
      nixosModules.environmentNode = {pkgs, ...}: {
        _module.args.unstable-pkgs = import unstable {
          inherit (pkgs) system;
          config.allowUnfree = true;
        };
        _module.args.llm-agents = llm-agents;
        _module.args.nixos-hardware = nixos-hardware;
        imports = [
          ./src/nix/nixos/modules/environment-node.nix
          sops-nix.nixosModules.sops
        ];
      };
      nixosModules.sops = sops-nix.nixosModules.sops;
      nixosModules.rp5 = {
        imports = [
          {_module.args.nixos-raspberrypi = nixos-raspberry;}
          nixos-raspberry.lib.int.full-nixos-raspberrypi-config
          nixos-raspberry.nixosModules.raspberry-pi-5.base
          nixos-raspberry.nixosModules.raspberry-pi-5.display-vc4
        ];
        # kernelboot 會在每次 switch 複製所有 generation，改用 kernel。
        boot.loader.raspberry-pi.bootloader = "kernel";
      };
      lib = {
        installEnvironment = import ./src/nix/nixos/install-environment.nix {inherit self;};
      };
    };
}
