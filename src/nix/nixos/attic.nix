{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.provision.attic;
in {
  options.provision.attic = {
    host = {
      enable = lib.mkEnableOption "作為 Attic 二進位快取伺服器";

      hostName = lib.mkOption {
        type = lib.types.str;
        default = "localhost";
        description = "用戶端用來連線至 Attic 伺服器的主機名稱。";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 8080;
        description = "Attic 伺服器監聽的連接埠。";
      };

      allowedHosts = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [];
        description = "Attic 伺服器額外接受的 Host 標頭。";
      };

      environmentFile = lib.mkOption {
        type = lib.types.nullOr lib.types.path;
        default = null;
        description = "包含 Attic 伺服器密鑰的 EnvironmentFile 路徑。";
      };
    };

    client = {
      enable = lib.mkEnableOption "使用 Attic 二進位快取";

      hostName = lib.mkOption {
        type = lib.types.str;
        default = "localhost";
        description = "Attic 伺服器的主機名稱。";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 8080;
        description = "Attic 伺服器的連接埠。";
      };

      cache = lib.mkOption {
        type = lib.types.str;
        default = "machines";
        description = "要使用的 Attic 快取。";
      };

      publicKey = lib.mkOption {
        type = lib.types.str;
        default = "";
        description = "用於驗證 Attic 快取的公開金鑰。";
      };

      configFile = lib.mkOption {
        type = lib.types.nullOr lib.types.path;
        default = null;
        description = "Attic 用戶端設定檔的路徑。";
      };
    };
  };

  config = lib.mkMerge [
    (lib.mkIf cfg.host.enable {
      environment.systemPackages = [pkgs.attic-client];
      networking.firewall.interfaces.tailscale0.allowedTCPPorts = [cfg.host.port];

      services.atticd = {
        enable = true;
        environmentFile = cfg.host.environmentFile;
        settings = {
          listen = "[::]:${toString cfg.host.port}";
          api-endpoint = "http://${cfg.host.hostName}:${toString cfg.host.port}/";
          allowed-hosts =
            ["${cfg.host.hostName}:${toString cfg.host.port}"]
            ++ cfg.host.allowedHosts;
        };
      };
    })

    (lib.mkIf cfg.client.enable {
      assertions = [
        {
          assertion = cfg.client.configFile != null;
          message = "啟用 provision.attic.client 時，必須設定 provision.attic.client.configFile。";
        }
      ];

      environment.systemPackages = [pkgs.attic-client];
      environment.etc."attic/config.toml" = lib.mkIf (cfg.client.configFile != null) {
        source = cfg.client.configFile;
      };

      nix.settings = {
        substituters = [
          "http://${cfg.client.hostName}:${toString cfg.client.port}/${cfg.client.cache}"
        ];
        trusted-public-keys = [cfg.client.publicKey];
      };

      systemd.services.attic-watch-store = {
        description = "將新的 Nix store 路徑上傳至 Attic";
        after = ["nix-daemon.service"];
        wants = ["nix-daemon.service"];
        wantedBy = ["multi-user.target"];
        environment.XDG_CONFIG_HOME = "/etc";
        serviceConfig = {
          ExecStart = "${pkgs.attic-client}/bin/attic watch-store ${cfg.client.cache}";
          Restart = "always";
          RestartSec = "30s";
        };
      };
    })
  ];
}
