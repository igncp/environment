{
  config,
  lib,
  pkgs,
  ...
} @ args: let
  home-manager = args."home-manager" or null;
  gui-config =
    if config.provision.gui.enable
    then {
      dconf.settings = {
        "org/gnome/desktop/background" = {
          picture-uri-dark = "file://${pkgs.nixos-artwork.wallpapers.nineish-dark-gray.src}";
        };
        "org/gnome/desktop/interface" = {
          color-scheme = "prefer-dark";
        };
      };

      gtk = {
        enable = true;
        theme = {
          name = "Adwaita-dark";
          package = pkgs.gnome-themes-extra;
        };
      };
    }
    else {};
  i3-config =
    if config.provision.gui.enable && config.provision.gui.desktop == "i3"
    then {
      xdg.configFile."i3/config".source = ../../config-files/i3-config;
    }
    else {};
in (lib.optionalAttrs (home-manager != null) {
  imports = lib.optional (home-manager != null) home-manager.nixosModules.home-manager;

  config = lib.mkIf (config.provision.home-manager.enable && home-manager != null) {
    home-manager.useGlobalPkgs = true;
    home-manager.useUserPackages = true;
    programs.dconf.enable = true;
    home-manager.users."${config.provision.user}" =
        {
          home.username = config.provision.user;
          home.homeDirectory = "/home/${config.provision.user}";
          home.packages = [];
          home.stateVersion = "26.05";
          home.file = {
            ".zshrc".source = ../../config-files/zsh.sh;
            ".local/share/provision/ps1.sh".source = ../../scripts/misc/ps1.sh;
          };
          programs.home-manager.enable = true;
          }
          // gui-config
          // i3-config;
  };
})
