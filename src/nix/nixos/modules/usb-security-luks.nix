{
  config,
  lib,
  ...
}: let
  cfg = config.provision.usb-security-luks;
  luks-usb-uuid = cfg.usb-uuid;
  # 可在 nixos-generate-config 產生的 hardware-configuration.nix 中找到。
  luks-device-name = cfg.luks-device-name;
in {
  options.provision.usb-security-luks = {
    enable = lib.mkEnableOption "使用 USB 金鑰解鎖 LUKS";
    usb-uuid = lib.mkOption {
      type = lib.types.str;
      default = "";
      description = "含有 bootkey.bin 的 FAT USB 磁碟區 UUID。";
    };
    luks-device-name = lib.mkOption {
      type = lib.types.str;
      default = "";
      description = "使用 USB 金鑰解鎖的 LUKS 裝置名稱。";
    };
  };

  config = lib.mkIf cfg.enable {
    assertions = [
      {
        assertion = luks-usb-uuid != "";
        message = "USB LUKS 設定中的 USB UUID 不可為空白。";
      }
      {
        assertion = luks-device-name != "";
        message = "USB LUKS 設定中的 LUKS UUID 不可為空白。";
      }
    ];

    # 建立 USB 金鑰的步驟：
    # > sudo mkfs.vfat -F 32 -n USBKEY /dev/sdX1
    # > sudo mkdir -p /mnt/usbkey && sudo mount /dev/sdX1 /mnt/usbkey
    # > sudo dd if=/dev/urandom of=/mnt/usbkey/bootkey.bin bs=512 count=8
    # > sudo chmod 400 /mnt/usbkey/bootkey.bin
    # > sudo cryptsetup luksAddKey /dev/sdY2 /mnt/usbkey/bootkey.bin
    # > sudo umount /mnt/usbkey
    boot.initrd = {
      availableKernelModules = [
        "usb_storage"
        "uas"
        "usbcore"
        "vfat"
        "nls_cp437"
        "nls_iso8859_1"
      ];
      systemd.enable = true;
      systemd.mounts = [
        {
          # 以唯讀方式掛載 USB，避免修改其中的金鑰檔案。
          what = "/dev/disk/by-uuid/${luks-usb-uuid}";
          where = "/mnt/key";
          type = "vfat";
          # 不讓缺少的 USB 金鑰無限期阻塞 initrd。
          options = "ro,x-systemd.device-timeout=10s";
        }
      ];
      luks.devices."${luks-device-name}" = {
        keyFile = "/mnt/key/bootkey.bin";
        # USB 不存在時，10 秒後會改為手動輸入密碼。
        keyFileTimeout = 10;
        keyFileSize = 4096;
      };
    };
  };
}
