# 手動設定：
# - 在 ~/.kodi/userdata/addon_data/plugin.video.youtube/settings.xml 設定 Google Console 憑證。
{
  config,
  lib,
  options,
  pkgs,
  ...
}: let
  cfg = config.provision.kodi;
in {
  options.provision.kodi.enable = lib.mkEnableOption "Kodi 媒體伺服器";

  config = lib.mkIf cfg.enable (lib.mkMerge [
    {
      services.xserver = {
        enable = true;
        desktopManager.kodi.enable = true;
        displayManager = {
          # Kodi 直接使用自動登入的工作階段，不需要 LightDM greeter。
          lightdm = {
            enable = true;
            greeter.enable = false;
          };
        };
      };
      services.displayManager = {
        # Kodi 使用 LightDM；避免通用 GUI 設定同時啟用 SDDM。
        sddm.enable = lib.mkForce false;
      };
      # kodi-rpi 將附加元件和 GLSL 著色器安裝在 share/kodi。
      environment.sessionVariables.KODI_HOME = "${config.services.xserver.desktopManager.kodi.package}/share/kodi";
      # 讓 Kodi 的媒體執行緒可以使用即時排程。
      security.rtkit.enable = true;
      hardware.bluetooth = {
        enable = true;
        powerOnBoot = true;
        settings.General.Enable = "Source,Sink,Media,Socket";
      };
      services.pipewire = {
        enable = true;
        alsa.enable = true;
        pulse.enable = true;
        wireplumber.enable = true;
      };
      services.displayManager.autoLogin = {
        enable = true;
        user = "igncp";
      };
      services.displayManager.defaultSession = "kodi";
      users.users.igncp = {
        extraGroups = ["input" "video" "audio"];
      };
      services.xserver.desktopManager.kodi.package = pkgs.kodi.withPackages (p:
        with p; [
          youtube
          inputstream-adaptive # 強烈建議安裝，讓 YouTube 能以 1080p 與 4K 串流。
        ]);
      # withPackages 只會包 kodi/kodi-standalone，補回 Kodi 的 remote 工具。
      environment.systemPackages = [
        (pkgs.linkFarm "kodi-remote-tools" (
          map (name: {
            name = "bin/${name}";
            path = "${pkgs.kodi}/bin/${name}";
          }) [
            "kodi-ps3remote"
            "kodi-wiiremote"
            "kodi-send"
            "kodi-TexturePacker"
            "TexturePacker"
          ]
        ))
      ];
    }
    (lib.optionalAttrs (options ? hardware.raspberry-pi) (lib.mkIf config.provision.rp5.enable {
      services.xserver.videoDrivers = ["modesetting"];
      # 在核心模組層級停用有問題的省電功能。
      # 否則 Wi-Fi 驅動程式有時會使開機程序停滯。
      boot.kernelParams = ["brcmfmac.feature_disable=0x82000"];
      hardware.raspberry-pi.config = {
        all = {
          options = {
            # 啟用 HDMI 的 4K 60 Hz 輸出，使高解析度播放更流暢。
            hdmi_enable_4kp60 = {
              enable = true;
              value = 1;
            };
            # 即使開機時偵測不到顯示器，仍保持 HDMI 啟用。
            hdmi_force_hotplug = {
              enable = true;
              value = 1;
            };
            # 使用顯示器的 EDID 音訊功能。
            hdmi_force_edid_audio = {
              enable = true;
              value = 1;
            };
          };

          dt-overlays = {
            # 啟用具備 512 MiB 連續記憶體的 KMS VC4 圖形，加強 4K 影片解碼與渲染。
            vc4-kms-v3d = {
              enable = true;
              params.cma-512.enable = true;
            };
            # 將 USB-C 控制器設為周邊設備的主機模式。
            dwc2 = {
              enable = true;
              params.dr_mode-host.enable = true;
            };
          };
        };
      };
    }))
  ]);
}
