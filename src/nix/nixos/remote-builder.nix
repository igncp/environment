{
  config,
  lib,
  ...
}: let
  cfg = config.provision.remote-builder;

  builderType = lib.types.submodule {
    options = {
      hostName = lib.mkOption {
        type = lib.types.str;
        description = "遠端建置器的主機名稱或 IP 位址。";
      };

      protocol = lib.mkOption {
        type = lib.types.nullOr (lib.types.enum ["ssh" "ssh-ng"]);
        default = "ssh";
        description = "與遠端建置器通訊所使用的協定。";
      };

      sshUser = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "登入遠端建置器所使用的使用者名稱。";
      };

      system = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "遠端建置器可建置的系統類型。";
      };

      systems = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [];
        description = "遠端建置器可建置的系統類型。";
      };

      maxJobs = lib.mkOption {
        type = lib.types.int;
        default = 1;
        description = "遠端建置器支援的並行工作數量。";
      };

      speedFactor = lib.mkOption {
        type = lib.types.numbers.nonnegative;
        default = 1;
        description = "遠端建置器的相對速度。";
      };

      supportedFeatures = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [];
        description = "遠端建置器支援的功能。";
      };

      mandatoryFeatures = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [];
        description = "遠端建置器要求的功能。";
      };

      publicHostKey = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "遠端建置器的 base64 編碼公開主機金鑰。";
      };
    };
  };
in {
  options.provision.remote-builder = {
    host = {
      enable = lib.mkEnableOption "作為遠端 Nix 建置器";

      user = lib.mkOption {
        type = lib.types.str;
        default = config.provision.user;
        description = "遠端用戶端登入時使用的使用者，且受信任可執行 Nix 建置。";
      };

      maxJobs = lib.mkOption {
        type = lib.types.either lib.types.int (lib.types.enum ["auto"]);
        default = "auto";
        description = "此主機允許的並行建置工作上限。";
      };

      cores = lib.mkOption {
        type = lib.types.int;
        default = 0;
        description = "Nix 每次建置可使用的 CPU 核心數；0 表示使用所有可用核心。";
      };

      authorizedPublicKeys = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [];
        description = "獲授權可將此主機用作遠端建置器的公開 SSH 金鑰。";
      };
    };

    client = {
      enable = lib.mkEnableOption "使用遠端 Nix 建置器";

      distributedBuilds = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "是否將建置分散到已設定的遠端建置器。";
      };

      useSubstitutes = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "遠端建置器是否可使用替代品，而不自行建置相依套件。";
      };

      is-weak = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "是否限制本機建置容量，優先使用遠端建置器，同時仍允許本機備援。";
      };

      sshKeyFile = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "用於向遠端建置器驗證的 SSH 私鑰路徑。";
      };

      builders = lib.mkOption {
        type = lib.types.listOf builderType;
        default = [];
        description = "此機器使用的遠端建置器。";
      };
    };
  };

  config = lib.mkMerge [
    (lib.mkIf cfg.host.enable {
      nix.settings = {
        trusted-users = [cfg.host.user];
        max-jobs = cfg.host.maxJobs;
        cores = cfg.host.cores;
      };

      users.users.${cfg.host.user}.openssh.authorizedKeys.keys = cfg.host.authorizedPublicKeys;
    })

    (lib.mkIf cfg.client.enable {
      # Nix 使用一般 ssh client，非互動模式會拒絕未知的 builder host key。
      # 首次連線時自動接受，避免需要手動設定 known_hosts。
      systemd.tmpfiles.rules = ["d /var/lib/nix 0755 root root -"];
      programs.ssh.extraConfig =
        lib.concatMapStrings (builder: ''
          Host ${builder.hostName}
              StrictHostKeyChecking accept-new
              UserKnownHostsFile /var/lib/nix/known_hosts
        '')
        cfg.client.builders;

      nix = {
        settings.builders-use-substitutes = cfg.client.useSubstitutes;
        settings.max-jobs = lib.mkIf cfg.client.is-weak (lib.mkDefault 1);
        settings.cores = lib.mkIf cfg.client.is-weak (lib.mkDefault 2);
        buildMachines =
          map (
            builder:
              builder
              // lib.optionalAttrs (cfg.client.sshKeyFile != null) {
                sshKey = cfg.client.sshKeyFile;
              }
          )
          cfg.client.builders;
        distributedBuilds = cfg.client.distributedBuilds;
      };
    })
  ];
}
