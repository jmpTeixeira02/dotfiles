{
  config,
  lib,
  pkgs,
  ...
}:

{
  imports = [
    ./hardware-configuration.nix
    ./disks/disko.nix
  ];

  config = {
    zramSwap.enable = true;
    boot.loader = {
      systemd-boot.enable = true;
      efi.canTouchEfiVariables = true;
    };
    boot.kernelPackages = pkgs.linuxPackages_latest;
    services = {
      btrfs.autoScrub.enable = true;
      fstrim.enable = true;
      lact = {
        enable = true;
        settings = {
          version = 7;
          daemon = {
            log_level = "info";
            admin_group = "wheel";
            disable_clocks_cleanup = false;
          };
          apply_settings_timer = 5;
          gpus = {
            "1002:73DF-1DA2:E445-0000:0b:00.0" = {
              fan_control_enabled = false;
              performance_level = "manual";
              power_profile_mode_index = 1; # #3D_APPLICATIONS
              voltage_offset = -100;
            };
          };
          current_profile = null;
          auto_switch_profiles = false;
        };
      };
    };
    hardware = {
      graphics = {
        enable = true;
        enable32Bit = true;
      };
      amdgpu.overdrive.enable = true;
    };

    console.keyMap = "pt-latin1";

    networking = {
      hostName = "joao";
      networkmanager = {
        enable = true;
        unmanaged = [
          "interface-name:virbr*"
          "interface-name:vnet*"
        ];
      };
    };

    # Needed for Homelab VM
    networking.hosts."192.168.122.11" = map (s: "${s}.yusukeeeee.dedyn.io") [
      "homepage"
      "auth"
      "jellyfin"
      "seerr"
      "droppedneedle"
      "navidrome"
      "papra"
      "dockhand"
      "traefik"
      "ddns-updater"
      "lldap"
      "prowlarr"
      "sonarr"
      "radarr"
      "torrent" # qBittorrent
      "slskd"
      "cups"
      "grafana"
      "suwayomi"
    ];

    time.timeZone = "Europe/Lisbon";

    programs.zsh.enable = true;

    users.mutableUsers = true;
    users.users = {
      joao = {
        uid = 1000;
        isNormalUser = true;
        extraGroups = [
          "wheel"
          "networkmanager"
          "video"
          "audio"
          "gamemode"
          "libvirtd"
        ];
        shell = pkgs.zsh;
        initialPassword = "temp";
      };
    };

    nix.settings.experimental-features = [
      "nix-command"
      "flakes"
    ];

    environment.systemPackages = with pkgs; [
      git
      llama-cpp-vulkan
    ];
    system.stateVersion = "26.05";
  };
}
