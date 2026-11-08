{config, lib, unstable-pkgs ? null, pkgs, ...}: lib.mkIf config.provision.tailscale.enable {
  environment.systemPackages = [
    (if unstable-pkgs != null then unstable-pkgs else pkgs).tailscale
  ];

  # https://nixos.wiki/wiki/Tailscale
  services.tailscale = {
    enable = true;
    package = (if unstable-pkgs != null then unstable-pkgs else pkgs).tailscale;
  };
}
