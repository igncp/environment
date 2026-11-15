{
  config,
  lib,
  unstable-pkgs,
  unstable,
  pkgs,
  ...
}: let
  cli = import ../../common/cli.nix {inherit unstable-pkgs;};
  local-rust-packages = import ../../common/local-rust-packages.nix {inherit pkgs;};
in {
  config = lib.mkMerge [
    (lib.mkIf config.provision.development.enable {
      environment.systemPackages = cli.pkgs-list ++ [local-rust-packages.provision_choose_config];
      provision.ai.enable = lib.mkDefault true;
      provision.ai.ollama.enable = lib.mkDefault true;
      provision.docker.enable = true;
      # 會更新 /etc/nix/nix.conf
      nix.channel.enable = false;
      nix.extraOptions = ''
        experimental-features = nix-command flakes
      '';
      nix.settings.nix-path = ["nixpkgs=${unstable.outPath}"];
      nix.registry.nixpkgs.flake = unstable;
      environment.sessionVariables = {
        NIX_PATH = pkgs.lib.mkForce "nixpkgs=${unstable.outPath}";
      };
      programs.zsh.interactiveShellInit = ''
        export NIX_PATH='nixpkgs=${unstable.outPath}'
      '';
      boot.binfmt.emulatedSystems =
        builtins.filter
        (system: system != pkgs.stdenv.hostPlatform.system)
        [
          "x86_64-linux"
          "aarch64-linux"
        ];
    })
    (lib.mkIf config.provision.development.go.enable {
      environment.systemPackages = [unstable-pkgs.go];
    })
    (lib.mkIf config.provision.gui.enable {
      provision.gui.applications = ["copyq"];
    })
  ];
}
