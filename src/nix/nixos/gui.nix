{
  lib,
  pkgs,
  config,
  unstable-pkgs ? pkgs,
  ...
}: let
  applications = with pkgs; {
    copyq = copyq;
    terminator = terminator;
    zoom = zoom-us;
    telegram = telegram-desktop;
    firefox = firefox;
    discord = discord;
    steam = steam;
    electrum = electrum;
    slack = slack;
    minecraft = prismlauncher;
  };
in {
  config = lib.mkMerge [
    (lib.mkIf config.provision.gui.enable {
      services.flatpak.enable = true;

      environment.systemPackages =
        (lib.optional config.provision.gui.vscode.enable unstable-pkgs.vscode)
        ++ (map (application: applications.${application}) config.provision.gui.applications)
        ++ [
          pkgs.xclip
        ];

      programs.hyprland.enable = config.provision.gui.desktop == "hyprland";

      xdg.portal.enable = true;
      xdg.portal.extraPortals = [
        pkgs.xdg-desktop-portal-gtk
      ];
      xdg.portal.config.common.default = "*";

      services.displayManager.sddm.enable = true;

      services.logind.lidSwitch = "ignore";
      # services.logind.settings.Login = ''
      # HandlePowerKey=suspend
      # IdleAction=suspend
      # IdleActionSec=20m
      # '';

      # 螢幕鎖
      programs.xss-lock.enable = true;

      programs.thunar.enable = true;

      services.libinput.enable = true;

      services.xserver.xkb = {
        layout = "us";
        variant = "";
      };

      services.printing.enable = true;

      # 聲音的
      services.pulseaudio.enable = false;
      security.rtkit.enable = true;
      services.pipewire = {
        enable = true;
        alsa.enable = true;
        alsa.support32Bit = true;
        pulse.enable = true;
      };

      # 允許非免費包
      nixpkgs.config.allowUnfree = true;

      qt = {
        enable = true;
        platformTheme = "gnome";
        style = "adwaita-dark";
      };

      nixpkgs.config.allowUnfreePredicate = pkg:
        builtins.elem (lib.getName pkg) [
          "1password-gui"
          "1password"
        ];

      programs.nm-applet.enable = true;

      systemd.targets.sleep.enable = false;
      systemd.targets.suspend.enable = false;
      systemd.targets.hibernate.enable = false;
      systemd.targets.hybrid-sleep.enable = false;
    })
    (lib.mkIf (config.provision.gui.enable && config.provision.gui.onePassword.enable) {
      programs._1password.enable = true;
      programs._1password-gui = {
        enable = true;
        polkitPolicyOwners = [config.provision.user];
      };
    })
    (lib.mkIf (config.provision.gui.enable && config.provision.gui.desktop == "hyprland") {
      services.displayManager.defaultSession = "hyprland";
      services.displayManager.sddm.wayland.enable = true;
    })
    (lib.mkIf (config.provision.gui.enable && config.provision.gui.desktop == "i3") {
      services.displayManager.defaultSession = "none+i3";
    })
  ];
}
