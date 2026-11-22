{lib, ...}: {
  options.provision.ssh-keys-request = lib.mkOption {
    type = lib.types.listOf lib.types.str;
    default = [];
    description = "要加入執行中 ssh-agent 的 SSH 私鑰絕對路徑。";
  };
}
