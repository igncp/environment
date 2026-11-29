{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.provision.backup-server;
in {
  options.provision.backup-server = {
    enable = lib.mkEnableOption "備份伺服器服務";

    borg.repositories = lib.mkOption {
      type = lib.types.attrsOf lib.types.attrs;
      default = {};
      # 本機備份請改用具有檔案系統儲存庫路徑的 backup-client。
      description = "傳遞至 services.borgbackup.repos 的 Borg 儲存庫。";
    };

    minio = {
      enable = lib.mkEnableOption "MinIO 物件儲存服務";
      settings = lib.mkOption {
        type = lib.types.attrs;
        default = {};
        description = "啟用 MinIO 時合併至 services.minio 的選項。";
      };
      openFirewall = lib.mkEnableOption "允許防火牆存取 MinIO";
      ports = lib.mkOption {
        type = lib.types.listOf lib.types.port;
        default = [9000 9001];
        description = "啟用 openFirewall 時要開放的 MinIO API 與主控台 TCP 連接埠。";
      };
    };
  };

  config = lib.mkIf cfg.enable (lib.mkMerge [
    {
      environment.systemPackages = [pkgs.borgbackup];
      services.borgbackup.repos = cfg.borg.repositories;
    }
    (lib.mkIf cfg.minio.enable {
      services.minio = cfg.minio.settings // {enable = true;};
    })
    (lib.mkIf (cfg.minio.enable && cfg.minio.openFirewall) {
      networking.firewall.allowedTCPPorts = cfg.minio.ports;
    })
  ]);
}
