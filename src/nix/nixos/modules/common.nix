{
  lib,
  unstable-pkgs,
  ...
}: {
  environment.etc = {
    "provision/zsh.sh".source = ../../../config-files/zsh.sh;
    "provision/shell_aliases.sh".source = ../../../config-files/.shell_aliases.sh;
    "provision/fzf.sh".source = ../../../config-files/fzf.sh;
    "provision/bookmarked-commands".source = ../../../config-files/bookmarked-commands;
    "provision/environment-scripts".source = ../../../scripts/toolbox;
    "provision/ps1.sh".source = ../../../scripts/misc/ps1.sh;
  };

  services.tailscale = {
    enable = true;
    package = lib.mkDefault unstable-pkgs.tailscale;
  };

  system.stateVersion = "26.05";
  programs.direnv.enable = true;

  environment.systemPackages = with unstable-pkgs; [
    ripgrep
    tmux
    neovim
    jq
    htop
    tailscale
    git
    fzf
  ];

  programs.zsh.enable = true;
  programs.zsh.shellAliases = {
    l = null;
    ll = null;
    ls = null;
  };
  programs.zsh.interactiveShellInit = ''
    source /etc/provision/zsh.sh
    export NIX_PATH='nixpkgs=${unstable-pkgs.path}'
  '';
  programs.zsh.promptInit = ''
    source /etc/provision/ps1.sh
    PS1="$(provision_get_ps1 $jobscount)"
    RPROMPT="$(provision_get_ps1_right)"
  '';
  programs.bash.interactiveShellInit = ''
    source /etc/provision/shell_aliases.sh
    source /etc/provision/fzf.sh
    source /etc/provision/ps1.sh
  '';
  programs.bash.shellAliases = {
    l = null;
    ll = null;
    ls = null;
  };
  programs.bash.promptInit = ''
    PS1='$(provision_get_ps1 "$(jobs)")'
  '';

  time.timeZone = lib.mkDefault "Asia/Hong_Kong";

  nix.gc = {
    automatic = true;
    dates = "daily"; # systemd timer 語法
    options = "--delete-older-than 2d";
  };

  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  # 讓 <nixpkgs> 在所有環境主機都能使用，不再依賴 nix-channel。
  # registry 由 `nixpkgs.flake.setFlakeRegistry` 自動指向建置用的 nixpkgs。
  nix.channel.enable = false;
  nix.settings.nix-path = ["nixpkgs=${unstable-pkgs.path}"];
  environment.sessionVariables = {
    NIX_PATH = lib.mkForce "nixpkgs=${unstable-pkgs.path}";
  };

  users.users.igncp = {
    isNormalUser = true;
    group = "igncp";
    extraGroups = ["wheel"];
    shell = lib.mkOverride 999 unstable-pkgs.zsh;
  };
  users.groups.igncp = {};
  users.users.root.shell = unstable-pkgs.zsh;
}
