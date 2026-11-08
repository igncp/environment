{
  config,
  lib,
  ...
}: let
  cfg = config.provision.backup-client;
  jobType = lib.types.submodule {
    options = {
      paths = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [];
        description = "此備份工作額外包含的路徑。";
      };
      settings = lib.mkOption {
        type = lib.types.attrs;
        default = {};
        description = "合併至原生 NixOS 備份工作的選項。";
      };
    };
  };
  withBackupPaths = jobs:
    lib.mapAttrs (_: job: job.settings // {paths = config.provision.pathsForBackup ++ job.paths;}) jobs;
in {
  options.provision = {
    backup-client = {
      enable = lib.mkEnableOption "備份用戶端工作";
      borg.jobs = lib.mkOption {
        type = lib.types.attrsOf jobType;
        default = {};
        description = "Borg 工作及傳遞至 services.borgbackup.jobs 的設定。";
      };
      restic.jobs = lib.mkOption {
        type = lib.types.attrsOf jobType;
        default = {};
        description = "Restic 工作及傳遞至 services.restic.backups 的設定。";
      };
    };
  };

  config = lib.mkIf cfg.enable {
    services.borgbackup.jobs = withBackupPaths cfg.borg.jobs;
    services.restic.backups = withBackupPaths cfg.restic.jobs;
  };
}
