{
  config,
  lib,
  pkgs,
  ...
}: let
  battery-status = pkgs.writeShellScriptBin "battery-status" ''
    #!/usr/bin/env bash
    set -euo pipefail

    for battery in /sys/class/power_supply/BAT*; do
      if [ -r "$battery/capacity" ]; then
        capacity="$(${pkgs.coreutils}/bin/cat "$battery/capacity")"
        status="$(${pkgs.coreutils}/bin/cat "$battery/status")"
        printf '%s%% %s\n' "$capacity" "$status"
        exit 0
      fi
    done

    echo "未找到電池"
    exit 1
  '';

  aliases = {
    BrightnessDecrease = "sudo brightnessctl s 10%-";
    BrightnessIncrease = "sudo brightnessctl s 10%+";
    BrightnessLowest = "sudo brightnessctl s 1";
    Battery = "${battery-status}/bin/battery-status";
  };
in
  lib.mkIf config.provision.portable-screen.enable {
    environment.systemPackages = [
      battery-status
      pkgs.brightnessctl
    ];

    programs.zsh.shellAliases = aliases;
    programs.bash.shellAliases = aliases;
  }
