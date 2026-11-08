{
  config,
  lib,
  ...
}: {
  config = lib.mkIf config.provision.gaming-infra.minecraft-server.enable {
    environment.etc."provision/minecraft/bukkit.yml".source = ../../../config-files/minecraft/bukkit.yml;

    provision.pathsForBackup = ["/var/lib/minecraft"];

    networking.firewall.allowedTCPPorts = [25565];

    virtualisation = {
      docker.enable = true;
      oci-containers = {
        backend = "docker";
        containers.minecraft = {
          image = "itzg/minecraft-server@sha256:769a826c340586e9d483a0eb6437b8e2c3611aea6a115ff072a2fe372d43e2be";
          autoStart = true;
          ports = ["25565:80"];
          volumes = [
            "/var/lib/minecraft:/data"
            "/etc/provision/minecraft/bukkit.yml:/data/bukkit.yml:ro"
          ];
          environment = {
            VERSION = "1.21.1";
            ONLINE_MODE = "false";
            EULA = "TRUE";
            SERVER_PORT = "80";
            TYPE = "PAPER";
          };
        };
      };
    };
  };
}
