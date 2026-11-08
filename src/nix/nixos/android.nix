# https://nixos.wiki/wiki/Android
{
  pkgs,
  config,
  lib,
  ...
}: lib.mkIf config.provision.android.enable {
  programs.adb.enable = true;
  users.users."${config.provision.user}".extraGroups = ["adbusers"];
  environment.variables = {
    ANDROID_HOME = "/home/${config.provision.user}/Android/Sdk";
  };
  environment.systemPackages = with pkgs; [
    android-studio
  ];
}
