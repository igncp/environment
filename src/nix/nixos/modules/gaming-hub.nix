{
  config,
  lib,
  pkgs,
  ...
}: {
  config = lib.mkMerge [
    (lib.mkIf config.provision.gaming-hub.enable {
      provision.gui = {
        enable = true;
        desktop = "i3";
      };

      provision.pathsForBackup = [
        "/home/${config.provision.user}/.local/share/PrismLauncher"
        "/home/${config.provision.user}/roms"
      ];

      systemd.tmpfiles.rules = [
        "d /home/${config.provision.user}/roms 0755 ${config.provision.user} users -"
      ];

      programs.steam.enable = true;
      hardware.steam-hardware.enable = true;

      environment.systemPackages = with pkgs; [
        steam
        prismlauncher
        retroarch-full
        gamemode
        mangohud
        gamescope
        stellarium
      ];
    })
  ];
}
