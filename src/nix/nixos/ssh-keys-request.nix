{
  config,
  pkgs,
  ...
}: let
  cfg = config.provision.ssh-keys-request;
  script = import ../derivations/ssh-keys-request.nix {
    inherit pkgs;
    keys = cfg;
  };
in {
  imports = [../common/ssh-keys-request-option.nix];

  environment.systemPackages = [script];
  programs.zsh.interactiveShellInit = "source ${script}/bin/ssh-keys-request\n";
}
