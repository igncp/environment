{
  config,
  lib,
  llm-agents,
  pkgs,
  ...
}: {
  config = lib.mkMerge [
    (lib.mkIf config.provision.ai.ollama.enable {
      services.ollama = {
        enable = true;
        host = "0.0.0.0";
      };
      # services.open-webui.enable = true;
      environment.systemPackages = with pkgs; [
        # python3Packages.chromadb
      ];
    })
    (lib.mkIf config.provision.ai.enable {
      environment.systemPackages = [
        llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.opencode
      ];
    })
  ];
}
