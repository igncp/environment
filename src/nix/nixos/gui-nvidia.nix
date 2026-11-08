{config, lib, ...}: lib.mkIf (config.provision.gui.enable && config.provision.gui.nvidia.enable) {
  # Make sure opengl is enabled
  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };

  # NVIDIA drivers are unfree.
  nixpkgs.config.allowUnfree = true;

  # Tell Xorg to use the nvidia driver
  services.xserver.videoDrivers = ["nvidia"];

  hardware.nvidia = {
    # Modesetting is needed for most wayland compositors
    modesetting.enable = true;

    # Use the open source version of the kernel module
    # Only available on driver 515.43.04+
    open = true;

    # Enable the nvidia settings menu
    nvidiaSettings = true;
  };
}
