# 使用 Forgejo 與 Gitea Actions runner 的本機 CI。
#
# 由環境節點模組載入。
#
# Forgejo 伺服器與本機 runner 位於同一部機器：
#
#   {
#     provision.forgejo-ci = {
#       enable = true;
#       forgejo = {
#         enable = true;
#         domain = "ci.example.com";
#       };
#       runners.local = {
#         tokenFile = "/run/secrets/forgejo-runner-token";
#         labels = ["native:host"];
#       };
#     };
#   }
#
# 僅作為 runner 的機器，指向其他位置的 Forgejo 伺服器：
#
#   {
#     provision.forgejo-ci = {
#       enable = true;
#       forgejo.rootUrl = "http://ci.example.com:8765/";
#       runners.remote = {
#         tokenFile = "/run/secrets/forgejo-runner-token";
#       };
#     };
#   }
#
# 在 Forgejo 的 Site Administration -> Actions -> Runners 建立 runner 註冊權杖，
# 或使用 Forgejo CLI 建立。請將權杖存放在 tokenFile 而非 token，
# 以免被複製到 Nix store。
#
# 在每部 runner 機器手動設定權杖檔案：
#
#   sudo sh -c 'umask 077; echo "TOKEN=<registration-token>" > /etc/forgejo-runner.env'
#
# 將權杖檔案複製到另一部 runner 主機：
#
#   sudo cat /etc/forgejo-runner.env | ssh root@<host> 'umask 077; cat > /etc/forgejo-runner.env'
#
# 檔案必須包含 TOKEN=... 行，且 root 必須可讀取，因為 systemd 會在降低權限前
# 讀取它。日後如有需要，可改用 sops-nix 的密鑰路徑。
#
# 部署後在 Forgejo 機器建立第一個管理員使用者，因為首次登入期間已停用註冊：
#
#   sudo -u forgejo forgejo admin user create \
#     --work-path /var/lib/forgejo \
#     --username super \
#     --password super --email admin@admin.com --admin
#
# 加入 Forgejo remote 並推送。除非已啟用 repository.ENABLE_PUSH_CREATE_USER，
# 否則儲存庫必須已存在：
#
#   git remote add origin ssh://forgejo@<forgejo-host>:2222/<username>/<repository>.git
#   git push -u origin main
{
  config,
  lib,
  pkgs,
  utils,
  ...
}: let
  cfg = config.provision.forgejo-ci;

  enabledRunners = lib.filterAttrs (_: runner: runner.enable) cfg.runners;

  runnerModule = {name, ...}: {
    options = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "是否啟用此 Gitea Actions runner。";
      };

      name = lib.mkOption {
        type = lib.types.str;
        default = name;
        defaultText = lib.literalExpression "runner 屬性名稱";
        description = "向 Forgejo 註冊 runner 時使用的名稱。";
      };

      url = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = ''
          Forgejo 執行個體的基礎 URL。預設為
          {option}`provision.forgejo-ci.forgejo.rootUrl`。
        '';
      };

      token = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = ''
          純文字註冊權杖。建議改用 {option}`tokenFile`，
          以免權杖存放在 Nix store。
        '';
      };

      tokenFile = lib.mkOption {
        type = lib.types.nullOr (lib.types.either lib.types.str lib.types.path);
        default = null;
        description = ''
          包含註冊權杖 `TOKEN` 變數的環境檔案。
          可從 Forgejo 網頁介面或 CLI 建立。
        '';
      };

      labels = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = ["native:host"];
        description = ''
          用於將 Forgejo Actions 工作對應到此 runner 的標籤。預設會在主機上
          直接執行工作，因此工作流程可使用 `runs-on: native`。
        '';
      };

      settings = lib.mkOption {
        type = lib.types.attrs;
        default = {};
        description = ''
          額外的 runner daemon 設定。請參閱
          <https://gitea.com/gitea/runner/src/branch/main/internal/pkg/config/config.example.yaml>。
        '';
      };

      hostPackages = lib.mkOption {
        type = lib.types.listOf lib.types.package;
        default = with pkgs; [
          bash
          coreutils
          curl
          gawk
          gitMinimal
          gnused
          nix
          nodejs
          wget
          docker
        ];
        description = "主機式 Actions 工作可使用的套件。";
      };
    };
  };
in {
  options.provision.forgejo-ci = {
    enable = lib.mkEnableOption "使用 Forgejo 與 Gitea Actions runner 的本機 CI";

    forgejo = {
      enable = lib.mkEnableOption "Forgejo 伺服器";

      domain = lib.mkOption {
        type = lib.types.str;
        default = "localhost";
        description = "Forgejo 伺服器的網域名稱。";
      };

      httpPort = lib.mkOption {
        type = lib.types.port;
        default = 8765;
        description = "Forgejo 網頁介面監聽的連接埠。";
      };

      sshPort = lib.mkOption {
        type = lib.types.port;
        default = 2222;
        description = "內建 Forgejo SSH 伺服器使用的連接埠。";
      };

      rootUrl = lib.mkOption {
        type = lib.types.str;
        default = "http://${cfg.forgejo.domain}:${toString cfg.forgejo.httpPort}/";
        defaultText = lib.literalExpression ''"http://''${config.provision.forgejo-ci.forgejo.domain}:''${toString config.provision.forgejo-ci.forgejo.httpPort}/"'';
        description = "Forgejo 伺服器的完整公開 URL。";
      };

      openFirewall = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "是否開放 Forgejo HTTP 與 SSH 連接埠。";
      };

      settings = lib.mkOption {
        type = (pkgs.formats.ini {}).type;
        default = {};
        description = ''
          額外的 Forgejo 設定，會寫入 `app.ini`。請參閱
          <https://forgejo.org/docs/latest/admin/config-cheat-sheet/>。
        '';
      };

      initialAdmin = {
        enable = lib.mkEnableOption "建立初始 Forgejo 管理員使用者";

        username = lib.mkOption {
          type = lib.types.str;
          default = "admin";
          description = "初始管理員使用者的使用者名稱。";
        };

        email = lib.mkOption {
          type = lib.types.str;
          default = "admin@example.com";
          description = "初始管理員使用者的電子郵件地址。";
        };

        passwordFile = lib.mkOption {
          type = lib.types.nullOr lib.types.path;
          default = null;
          description = "包含初始管理員密碼的檔案。";
        };
      };
    };

    runners = lib.mkOption {
      type = lib.types.attrsOf (lib.types.submodule runnerModule);
      default = {};
      description = ''
        要部署的 Gitea Actions runner。在 Forgejo 機器上預設使用本機伺服器；
        在其他機器上請明確設定 {option}`url` 或
        {option}`provision.forgejo-ci.forgejo.rootUrl`。
      '';
    };
  };

  config = lib.mkIf cfg.enable (lib.mkMerge [
    (lib.mkIf cfg.forgejo.enable {
      services.forgejo = {
        enable = true;
        settings =
          lib.recursiveUpdate {
            server = {
              DOMAIN = cfg.forgejo.domain;
              ROOT_URL = cfg.forgejo.rootUrl;
              HTTP_PORT = cfg.forgejo.httpPort;
              SSH_DOMAIN = cfg.forgejo.domain;
              SSH_PORT = cfg.forgejo.sshPort;
              START_SSH_SERVER = true;
            };
            actions.ENABLED = true;
            service.DISABLE_REGISTRATION = true;
            repository.ENABLE_PUSH_CREATE_USER = true;
          }
          cfg.forgejo.settings;
      };

      assertions = lib.mkIf cfg.forgejo.initialAdmin.enable [
        {
          assertion = cfg.forgejo.initialAdmin.passwordFile != null;
          message = "啟用初始管理員使用者時，必須設定 provision.forgejo-ci.forgejo.initialAdmin.passwordFile。";
        }
      ];

      systemd.services.forgejo-init-admin = lib.mkIf cfg.forgejo.initialAdmin.enable {
        description = "建立初始 Forgejo 管理員使用者";
        after = ["forgejo.service"];
        requires = ["forgejo.service"];
        wantedBy = ["multi-user.target"];
        serviceConfig = {
          Type = "oneshot";
          RemainAfterExit = true;
          User = config.services.forgejo.user;
          Group = config.services.forgejo.group;
          ExecStart = pkgs.writeShellScript "forgejo-init-admin" ''
            set -euo pipefail

            if ${config.services.forgejo.package}/bin/forgejo admin user list \
              --work-path ${lib.escapeShellArg config.services.forgejo.stateDir} \
              | ${pkgs.gawk}/bin/awk '{print $2}' \
              | ${pkgs.gnugrep}/bin/grep -Fx ${lib.escapeShellArg cfg.forgejo.initialAdmin.username} >/dev/null; then
              exit 0
            fi

            ${config.services.forgejo.package}/bin/forgejo admin user create \
              --work-path ${lib.escapeShellArg config.services.forgejo.stateDir} \
              --username ${lib.escapeShellArg cfg.forgejo.initialAdmin.username} \
              --password "$(cat ${lib.escapeShellArg cfg.forgejo.initialAdmin.passwordFile})" \
              --email ${lib.escapeShellArg cfg.forgejo.initialAdmin.email} \
              --admin
          '';
        };
      };

      environment.systemPackages = [config.services.forgejo.package];

      networking.firewall = lib.mkIf cfg.forgejo.openFirewall {
        allowedTCPPorts = [cfg.forgejo.httpPort cfg.forgejo.sshPort];
      };
    })

    (lib.mkIf (enabledRunners != {}) {
      # 讓 host job 可以使用 Docker：啟動 daemon 並把使用者加入 docker 群組。
      provision.docker.enable = true;

      services.gitea-actions-runner.instances = lib.mapAttrs' (name: runner:
        lib.nameValuePair name {
          enable = true;
          inherit (runner) labels settings hostPackages;
          name = runner.name;
          url =
            if runner.url != null
            then runner.url
            else lib.removeSuffix "/" cfg.forgejo.rootUrl;
          token = runner.token;
          tokenFile = runner.tokenFile;
        })
      enabledRunners;

      # DynamicUser 的 id-mapped 掛載會將狀態目錄標記為 noexec，
      # 導致主機工作無法執行在其工作區建置的二進位檔。
      systemd.services = lib.mapAttrs' (name: _:
        lib.nameValuePair "gitea-runner-${utils.escapeSystemdPath name}" {
          serviceConfig = {
            ExecPaths = ["/var/lib/gitea-runner/${name}"];
            # host label 不會自動加入 docker 群組，需手動授予 socket 存取權。
            SupplementaryGroups = ["docker"];
          };
        })
      enabledRunners;

      assertions = map (name: {
        assertion =
          enabledRunners.${name}.token
          != null
          || enabledRunners.${name}.tokenFile != null;
        message = "provision.forgejo-ci.runners.${name} 必須設定 token 或 tokenFile 其中之一。";
      }) (lib.attrNames enabledRunners);
    })
  ]);
}
