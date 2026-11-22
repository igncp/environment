# https://home-manager-options.extranix.com
{unstable-pkgs, ...}: let
  home_dir = builtins.getEnv "HOME";
  user = builtins.getEnv "USER";
in {
  imports = [
    ./ssh-keys-request.nix
  ];

  home = {
    username = user;
    homeDirectory = home_dir;
    stateVersion = "26.05";
    packages = (import ../common/cli.nix {inherit unstable-pkgs;}).pkgs-list;
    enableNixpkgsReleaseCheck = false;
  };
  programs.home-manager.enable = true;
  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };
}
