# https://nixos.wiki/wiki/VirtualBox
{
  config,
  lib,
  ...
}: lib.mkMerge [
  (lib.mkIf config.provision.gui.virtManager.enable {
    programs.virt-manager.enable = true;
    users.groups.libvirtd.members = [config.provision.user];
    virtualisation.libvirtd.enable = true;
    virtualisation.spiceUSBRedirection.enable = true;
  })
  (lib.mkIf config.provision.gui.virtualBox.enable {
    users.extraGroups.vboxusers.members = [config.provision.user];
    # virtualisation.virtualbox.guest.enable = true;
    # virtualisation.virtualbox.guest.x11 = true;
    virtualisation.virtualbox.host.enable = true;
    # virtualisation.virtualbox.host.enableExtensionPack = true; # 這需要很長時間才能安裝
  })
]
