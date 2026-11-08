{
  config,
  lib,
  ...
}: {
  config = lib.mkIf (config.provision.k3s.role != "none") (lib.mkMerge [
    {
      # https://github.com/NixOS/nixpkgs/blob/master/pkgs/applications/networking/cluster/k3s/docs/USAGE.md
      networking.firewall.allowedTCPPorts = [
        6443
      ];
      services.k3s.enable = true;
    }
    (lib.mkIf (config.provision.k3s.role == "server") {
      services.k3s.role = "server";
    })
    (lib.mkIf (config.provision.k3s.role == "agent") {
      services.k3s.role = "agent";
        # # 加入 configuration.nix
        # services.k3s = {
        #   serverAddr = "https://192.168.X.X:6443";
        #   # 伺服器上：sudo cat /var/lib/rancher/k3s/server/node-token | oscopy
        #   token = "...";
        #   extraFlags = "--node-label foo=bar --node-ip=<tailscale-ip> --flannel-iface=tailscale0 --node-name=foo";
        # };
        # environment.etc."rancher/k3s/registries.yaml".text = ''
        #   mirrors:
        #     "foo:5000":
        #       endpoint:
        #         - "http://foo:5000"
        # '';
    })
    (lib.mkIf config.provision.rp5.enable {
      boot.kernelParams = [
        "cgroup_enable=cpuset"
        "cgroup_enable=memory"
        "cgroup_memory=1"
      ];
    })
  ]);
}
