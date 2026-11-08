{
  pkgs,
  lib,
  config,
  ...
}: let
  usb-uuid = config.provision.usb-pam.uuid;
  # 生成 hash 並寫入 project config：
  # sudo sha256sum /mnt/usbkey/.nixos-auth/keyfile | awk '{print $1}' >> project/.config/usb-pam
  expected-hash = config.provision.usb-pam.expected-hash;
  usbKeyAuthScript = pkgs.writeShellScript "usb-keyfile-check" ''
    EXPECTED_HASH="${expected-hash}"
    USB_UUID="${usb-uuid}"

    MNT_DIR=$(${pkgs.coreutils}/bin/mktemp -d)
    if ${pkgs.util-linux}/bin/mount "/dev/disk/by-uuid/$USB_UUID" "$MNT_DIR" > /dev/null 2>&1; then
      KEY_FILE="$MNT_DIR/.nixos-auth/keyfile"
      if [ -f "$KEY_FILE" ]; then
        LIVE_HASH=$(${pkgs.coreutils}/bin/sha256sum "$KEY_FILE" | ${pkgs.gawk}/bin/awk '{print $1}')
        ${pkgs.util-linux}/bin/umount "$MNT_DIR"
        ${pkgs.coreutils}/bin/rmdir "$MNT_DIR"
        if [ "$LIVE_HASH" = "$EXPECTED_HASH" ]; then
          exit 0
        fi
        printf '%s\n' "USB 安全鎖入面嘅 key file 唔啱。" >&2
      else
        ${pkgs.util-linux}/bin/umount "$MNT_DIR"
        ${pkgs.coreutils}/bin/rmdir "$MNT_DIR"
        printf '%s\n' "USB 安全鎖入面搵唔到 key file。" >&2
      fi
    else
      ${pkgs.coreutils}/bin/rmdir "$MNT_DIR"
      printf '%s\n' "搵唔到 USB 安全鎖，或者無法掛載佢。" >&2
    fi
    exit 1
  '';
in {
  config = lib.mkIf config.provision.usb-pam.enable {
        assertions = [
          {
            assertion = usb-uuid != "";
            message = "USB PAM 設定入面嘅 USB UUID 唔可以係空白。";
          }
          {
            assertion = expected-hash != "";
            message = "USB PAM 設定入面嘅 SHA hash 唔可以係空白。";
          }
        ];

        environment.systemPackages = [
          pkgs.util-linux
          pkgs.coreutils
          pkgs.gawk
        ];

        security.pam.services.sudo.rules.auth.scriptBypass = {
          enable = true;
          control = "requisite";
          modulePath = "pam_exec.so";
          args = ["seteuid" "${usbKeyAuthScript}"];
          order = 100;
        };
  };
}
