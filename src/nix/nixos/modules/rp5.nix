{
  config,
  lib,
  ...
}: {
  config = lib.mkIf config.provision.rp5.enable {
    boot.initrd.availableKernelModules = ["dm-aes-ce" "dm-crypt"];

    zramSwap = {
      enable = true;
      algorithm = "zstd";
      memoryPercent = 50;
    };

    swapDevices = [
      {
        device = "/var/lib/swapfile";
        size = 8192;
      }
    ];
  };
}
