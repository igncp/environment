{
  config,
  lib,
  options,
  pkgs,
  ...
}: let
  cfg = config.provision.observability;
  specs-script = pkgs.writeShellScript "node-exporter-specs" (builtins.readFile ./observability-specs.sh);
in {
  options.provision.observability = {
    client = {
      enable = lib.mkEnableOption "Node Exporter 客戶端";

      port = lib.mkOption {
        type = lib.types.port;
        default = 9100;
        description = "Node Exporter 監聽的連接埠。";
      };

      listenAddress = lib.mkOption {
        type = lib.types.str;
        default = "0.0.0.0";
        description = "Node Exporter 監聽的位址。";
      };

      openFirewall = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "是否在 Tailscale 介面開放 Node Exporter 連接埠。";
      };
    };

    server = {
      enable = lib.mkEnableOption "Loki、Grafana 與 Prometheus 伺服器";

      lokiPort = lib.mkOption {
        type = lib.types.port;
        default = 3100;
        description = "Loki HTTP 監聽的連接埠。";
      };

      prometheusPort = lib.mkOption {
        type = lib.types.port;
        default = 9090;
        description = "Prometheus 監聽的連接埠。";
      };

      grafanaPort = lib.mkOption {
        type = lib.types.port;
        default = 3000;
        description = "Grafana 監聽的連接埠。";
      };

      grafanaAddress = lib.mkOption {
        type = lib.types.str;
        description = "Grafana 監聽的位址，啟用伺服器時必填。";
      };

      adminUser = lib.mkOption {
        type = lib.types.str;
        default = "admin";
        description = "Grafana 管理員使用者名稱。";
      };

      adminPasswordFile = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Grafana 管理員密碼檔案；未設定時使用 Grafana 預設值。";
      };

      grafanaSecretKey = lib.mkOption {
        type = lib.types.str;
        default = "SW2YcwTIb9zpOOhoPsMm";
        description = "Grafana 簽署資料來源所用的密鑰，建議以 SOPS 覆寫。";
      };

      retentionTime = lib.mkOption {
        type = lib.types.str;
        default = "30d";
        description = "Prometheus 指標保留時間。";
      };

      scrapeTargets = lib.mkOption {
        type = lib.types.listOf (lib.types.submodule {
          options = {
            host = lib.mkOption {
              type = lib.types.str;
              description = "套用到指標的 host 標籤。";
            };
            target = lib.mkOption {
              type = lib.types.str;
              description = "Prometheus 要抓取的 host:port。";
            };
          };
        });
        default = [];
        description = "Prometheus 要抓取的 Node Exporter 目標。";
      };

      dashboardsPath = lib.mkOption {
        type = lib.types.nullOr lib.types.path;
        default = null;
        description = "要 provision 的 Grafana dashboard 目錄或檔案。";
      };

      openFirewall = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "是否在 Tailscale 介面開放伺服器連接埠。";
      };
    };

    logs = {
      enable = lib.mkEnableOption "將 systemd 與 kernel journal 送至 Loki";

      lokiUrl = lib.mkOption {
        type = lib.types.str;
        default = "";
        description = "Loki push API 的完整 URL。";
      };
    };
  };

  config = lib.mkMerge [
    {
      assertions = [
        {
          assertion = !cfg.server.enable || options.provision.observability.server.grafanaAddress.isDefined;
          message = "啟用 provision.observability.server 時，必須設定 provision.observability.server.grafanaAddress。";
        }
        {
          assertion = !cfg.logs.enable || cfg.logs.lokiUrl != "";
          message = "啟用 provision.observability.logs 時，必須設定 provision.observability.logs.lokiUrl。";
        }
      ];

      services.alloy.enable = cfg.logs.enable;

      environment.etc."alloy/journal.alloy" = lib.mkIf cfg.logs.enable {
        text = ''
          loki.write "default" {
            endpoint {
              url = "${cfg.logs.lokiUrl}"
            }
          }

          loki.relabel "journal" {
            forward_to = [loki.write.default.receiver]

            rule {
              source_labels = ["__journal__systemd_unit"]
              target_label  = "unit"
            }

            rule {
              source_labels = ["__journal__transport"]
              target_label  = "transport"
            }
          }

          loki.process "journal" {
            forward_to = [loki.relabel.journal.receiver]

            // 捨棄 OpenSSH mm_reap 結束日誌。
            stage.drop {
              expression = ".*mm_reap: child terminated by signal 15.*"
            }

            // 捨棄 Tailscale magicsock 探索日誌。
            stage.drop {
              expression = ".*magicsock: disco:.*"
            }

            // 捨棄 registry 服務的除錯追蹤區塊。
            stage.drop {
              expression = ".*level=debug.*service=registry.*"
            }
          }

          // journal 包含核心項目，也包括 `dmesg` 顯示的訊息。
          loki.source.journal "system" {
            forward_to = [loki.process.journal.receiver]
            labels = {
              host = "${config.networking.hostName}",
            }
          }
        '';
      };
    }

    (lib.mkIf cfg.server.enable {
      services = {
        loki = {
          enable = true;
          configuration = {
            auth_enabled = false;
            server = {
              http_listen_port = cfg.server.lokiPort;
              grpc_listen_port = cfg.server.lokiPort + 1;
            };
            common = {
              instance_addr = "127.0.0.1";
              path_prefix = "/var/lib/loki";
              storage.filesystem = {
                chunks_directory = "/var/lib/loki/chunks";
                rules_directory = "/var/lib/loki/rules";
              };
              replication_factor = 1;
              ring = {
                kvstore.store = "inmemory";
                instance_addr = "127.0.0.1";
              };
            };
            schema_config.configs = [
              {
                from = "2024-01-01";
                store = "tsdb";
                object_store = "filesystem";
                schema = "v13";
                index = {
                  prefix = "index_";
                  period = "24h";
                };
              }
            ];
            ruler.storage.type = "local";
          };
        };

        prometheus = {
          enable = true;
          listenAddress = "0.0.0.0";
          port = cfg.server.prometheusPort;
          retentionTime = cfg.server.retentionTime;
          globalConfig.scrape_interval = "30s";
          scrapeConfigs = lib.optionals (cfg.server.scrapeTargets != []) [
            {
              job_name = "node";
              static_configs =
                map (target: {
                  targets = [target.target];
                  labels.host = target.host;
                })
                cfg.server.scrapeTargets;
            }
          ];
        };

        grafana = {
          enable = true;
          settings = {
            server = {
              http_addr = cfg.server.grafanaAddress;
              http_port = cfg.server.grafanaPort;
            };
            security =
              {
                admin_user = cfg.server.adminUser;
                secret_key = cfg.server.grafanaSecretKey;
              }
              // lib.optionalAttrs (cfg.server.adminPasswordFile != null) {
                admin_password = "$__file{${cfg.server.adminPasswordFile}}";
              };
          };
          provision.datasources.settings.datasources = [
            {
              name = "Prometheus";
              type = "prometheus";
              access = "proxy";
              uid = "prometheus";
              url = "http://127.0.0.1:${toString cfg.server.prometheusPort}";
              isDefault = true;
            }
            {
              name = "Loki";
              type = "loki";
              access = "proxy";
              uid = "loki";
              url = "http://127.0.0.1:${toString cfg.server.lokiPort}";
            }
          ];
          provision.dashboards.settings.providers = lib.optionals (cfg.server.dashboardsPath != null) [
            {
              name = "provisioned";
              type = "file";
              disableDeletion = true;
              allowUiUpdates = false;
              options.path = cfg.server.dashboardsPath;
            }
          ];
        };
      };

      networking.firewall.interfaces.tailscale0.allowedTCPPorts = lib.optionals cfg.server.openFirewall [
        cfg.server.lokiPort
        cfg.server.prometheusPort
        cfg.server.grafanaPort
      ];
    })

    (lib.mkIf cfg.client.enable {
      services.prometheus.exporters.node = {
        enable = true;
        port = cfg.client.port;
        listenAddress = cfg.client.listenAddress;
        extraFlags = [
          "--collector.textfile.directory=/var/lib/node_exporter/textfile_collector"
        ];
      };

      systemd = {
        tmpfiles.rules = [
          "d /var/lib/node_exporter/textfile_collector 0755 root root -"
        ];

        services.node-exporter-specs = {
          description = "匯出 node_exporter 的硬體規格";
          path = with pkgs; [
            coreutils
            dmidecode
            gawk
            gnugrep
            gnused
            iproute2
            pciutils
            util-linux
          ];
          serviceConfig = {
            Type = "oneshot";
            ExecStart = specs-script;
          };
        };

        timers.node-exporter-specs = {
          wantedBy = ["timers.target"];
          timerConfig = {
            OnBootSec = "1m";
            OnUnitActiveSec = "10m";
          };
        };
      };

      networking.firewall.interfaces.tailscale0.allowedTCPPorts = lib.optionals cfg.client.openFirewall [
        cfg.client.port
      ];
    })
  ];
}
