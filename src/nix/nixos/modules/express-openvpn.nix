{
  config,
  lib,
  ...
}: let
  cfg = config.provision.express-openvpn;
in {
  options.provision.express-openvpn = {
    enable = lib.mkEnableOption "ExpressVPN OpenVPN 服務";
    autoStart = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "是否於開機時啟動 ExpressVPN OpenVPN 服務。";
    };
  };

  config = lib.mkIf cfg.enable {
    provision.pathsForBackup = [
      "/etc/nixos/vpn/expressvpn.ovpn"
      "/etc/nixos/vpn/auth.txt"
    ];

    # 手動啟動：sudo systemctl start openvpn-myExpressVPN
    services.openvpn.servers.myExpressVPN = {
      # https://portal.expressvpn.com/setup
      # 請從 ExpressVPN 網站下載 .ovpn 檔案。
      # auth.txt 的第一行應為 ExpressVPN 使用者名稱，第二行應為密碼。
      config = ''
        config /etc/nixos/vpn/expressvpn.ovpn
        auth-user-pass /etc/nixos/vpn/auth.txt
      '';
      updateResolvConf = true;
      autoStart = cfg.autoStart;
    };
  };
}
