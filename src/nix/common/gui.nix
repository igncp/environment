{
  config,
  lib,
  pkgs,
  ...
} @ args: let
  unstable-pkgs = args.unstable-pkgs or pkgs;
  wallpaper-update = pkgs.makeDesktopItem {
    name = "wallpaper-update";
    desktopName = "Wallpaper Update";
    comment = "Choose and apply a downloaded wallpaper";
    exec = "/etc/provision/wallpaper_update.sh";
    icon = "preferences-desktop-wallpaper";
    categories = ["Settings" "Utility"];
  };
in {
  config = lib.mkIf config.provision.gui.enable {
    environment.systemPackages = with pkgs; [
      _1password-cli
      acpi
      arandr
      blueman
      cairo
      deskflow # https://github.com/deskflow/deskflow
      feh
      flameshot
      gedit
      ghostty
      gimp
      gtk4
      libsForQt5.qt5ct
      lxappearance
      mission-center # https://gitlab.com/mission-center-devs/mission-center
      nextcloud-client
      pavucontrol
      powertop
      rpi-imager # 需要暫時將用戶加入'disk'群組: `sudo usermod -aG disk $USER`
      rofi
      terminator
      variety
      vlc
      webcamoid
      xsetroot

      paprefs
      tigervnc
      unstable-pkgs.libreoffice-qt # 需要`unstable-pkgs`先可以用密碼保護嘅檔案
      hunspell
      dillo

      i3
      i3blocks
      i3status
      pasystray
      xdotool

      adw-gtk3
      brightnessctl
      dunst
      hypridle # https://wiki.hypr.land/Hypr-Ecosystem/hypridle/
      hyprpaper
      libnotify # For `notify-send`
      lxqt.lxqt-sudo
      networkmanagerapplet
      playerctl
      waybar
      wdisplays
      wev
      wl-clipboard
      wallpaper-update
    ]
    ++ (
      if pkgs.stdenv.hostPlatform.system == "x86_64-linux"
      then [
        anki-bin
        google-chrome
        pdfsam-basic # https://github.com/torakiki/pdfsam
        librime
        rime-data
        (ibus-with-plugins.override {
          plugins = [ibus-engines.rime];
        })
      ]
      else if pkgs.stdenv.hostPlatform.system == "aarch64-linux"
      then [chromium]
      else []
    );

    fonts.packages = with pkgs; [
      noto-fonts
      noto-fonts-cjk-sans
      noto-fonts-color-emoji
      liberation_ttf
      nerd-fonts.jetbrains-mono
    ];

    environment.etc."provision/wallpaper_update.sh" = {
      source = ../../scripts/misc/wallpaper_update.sh;
      mode = "0755";
    };
  };
}
