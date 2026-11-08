{
  config,
  lib,
  pkgs,
  ...
}: {
  config = lib.mkMerge [
    (lib.mkIf config.provision.docker.enable {
      virtualisation.docker.enable = true;
      users.users.${config.provision.user}.extraGroups = ["docker"];
    })
    (lib.mkIf config.provision.n8n.enable {
      services.n8n.enable = true;
    })
    (lib.mkIf config.provision.printing.enable {
      environment.systemPackages = with pkgs; [simple-scan];
      services.avahi = {
        enable = true;
        nssmdns4 = true;
        openFirewall = true;
      };
      services.printing = {
        enable = true;
        drivers = with pkgs; [
          cups-browsed
          cups-filters
          hplip
          hplipWithPlugin
        ];
      };
    })
    (lib.mkIf config.provision.expressvpn.enable {
      environment.systemPackages = with pkgs; [expressvpn];
      services.expressvpn.enable = true;
    })
  ];
}
