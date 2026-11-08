{config, lib, pkgs, ...}: lib.mkIf (config.provision.gui.enable && config.provision.gui.desktop == "lxqt") {
  services.xserver.desktopManager.lxqt.enable = true;
  services.displayManager.defaultSession = "lxqt";
  services.xserver.enable = true;

  environment.systemPackages = with pkgs; [
    feh
  ];
}
