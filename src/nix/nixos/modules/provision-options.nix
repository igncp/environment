{lib, ...}: {
  options.provision = {
    user = lib.mkOption {
      type = lib.types.str;
      default = "igncp";
      description = "由 Provision 模組管理的使用者。";
    };

    android.enable = lib.mkEnableOption "Android 開發工具";
    ai = {
      enable = lib.mkEnableOption "OpenCode AI 程式設計代理";
      ollama.enable = lib.mkEnableOption "Ollama AI 服務";
    };
    blocky.enable = lib.mkEnableOption "Blocky DNS";
    docker.enable = lib.mkEnableOption "Docker";
    expressvpn.enable = lib.mkEnableOption "ExpressVPN";
    gaming-hub = {
      enable = lib.mkEnableOption "遊戲中心";
    };
    gaming-infra = {
      minecraft-server.enable = lib.mkEnableOption "Minecraft Paper 伺服器";
    };
    home-manager.enable = lib.mkEnableOption "Home Manager 整合";
    n8n.enable = lib.mkEnableOption "n8n";
    pathsForBackup = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [];
      description = "由模組與使用端提供給每個已設定 backup-client 工作的路徑。";
    };
    printing.enable = lib.mkEnableOption "printing";
    rp5.enable = lib.mkEnableOption "Raspberry Pi 5 專用設定";
    smartd.enable = lib.mkEnableOption "SMART 監控";
    tailscale.enable = lib.mkEnableOption "Tailscale";

    development = {
      enable = lib.mkEnableOption "常用開發工具";
      go.enable = lib.mkEnableOption "Go 開發工具";
    };

    portable-screen.enable = lib.mkEnableOption "可攜式螢幕常用別名";

    k3s.role = lib.mkOption {
      type = lib.types.enum ["none" "server" "agent"];
      default = "none";
      description = "K3s 節點角色。";
    };

    gui = {
      enable = lib.mkEnableOption "圖形化桌面";
      desktop = lib.mkOption {
        type = lib.types.enum ["i3" "cinnamon" "lxqt" "hyprland"];
        default = "i3";
        description = "要設定的桌面環境。";
      };
      nvidia.enable = lib.mkEnableOption "NVIDIA 顯示卡支援";
      vscode.enable = lib.mkEnableOption "Visual Studio Code";
      onePassword.enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "1Password 桌面整合。";
      };
      virtManager.enable = lib.mkEnableOption "Virt Manager 虛擬機管理工具";
      virtualBox.enable = lib.mkEnableOption "VirtualBox 主機支援";
      applications = lib.mkOption {
        type = lib.types.listOf (lib.types.enum [
          "copyq"
          "terminator"
          "zoom"
          "telegram"
          "firefox"
          "discord"
          "steam"
          "electrum"
          "slack"
          "minecraft"
        ]);
        default = [];
        description = "要安裝的桌面應用程式。";
      };
    };

    usb-pam = {
      enable = lib.mkEnableOption "USB 金鑰 PAM 驗證";
      uuid = lib.mkOption {
        type = lib.types.str;
        default = "";
      };
      expected-hash = lib.mkOption {
        type = lib.types.str;
        default = "";
      };
    };
  };
}
