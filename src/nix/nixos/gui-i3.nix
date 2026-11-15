{
  config,
  lib,
  pkgs,
  ...
}:
lib.mkIf (config.provision.gui.enable && config.provision.gui.desktop == "i3") {
  environment.systemPackages = with pkgs; [
    pasystray
    picom
  ];

  # 啟用 X11 視窗系統。
  services.xserver.enable = true;
  services.xserver.windowManager.i3 = {
    enable = true;
    configFile = "/etc/provision/i3-config";
    extraPackages = with pkgs; [
      i3status
      i3lock
      i3blocks
    ];
  };

  environment.etc."provision/i3-config".source = ../../config-files/i3-config;
  environment.etc."provision/i3blocks-config".source =
    ../../config-files/i3blocks-config;
  environment.etc."provision/i3blocks" = {
    source = pkgs.runCommand "i3blocks-scripts" {} ''
      cp -r ${../../scripts/misc/i3blocks} "$out"
      chmod 0755 "$out"/*
    '';
  };
  environment.etc."provision/i3/choose_terminal.sh" = {
    source = ../../scripts/misc/choose_terminal.sh;
    mode = "0755";
  };
  environment.etc."provision/i3/rofi_simple.sh" = {
    source = ../../scripts/misc/rofi_simple.sh;
    mode = "0755";
  };
  environment.etc."provision/i3/rofi_sudo.sh" = {
    source = ../../scripts/misc/rofi_sudo.sh;
    mode = "0755";
  };
}
