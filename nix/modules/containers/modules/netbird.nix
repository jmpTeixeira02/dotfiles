{
  flake.modules.nixos.homelab-containers-netbird =
    {
      config,
      lib,
      ...
    }:

    {
      sops = {
        secrets = {
          "network/netbirdToken" = {
            sopsFile = ./secrets.yaml;
          };
        };
      };

      systemd.tmpfiles.rules = [
        "d ${config.mySystem.serviceData}/netbird 0755 homelab homelab -"
      ];

      virtualisation.oci-containers.containers.netbird = {
        image = "ghcr.io/netbirdio/netbird:0.86.1-rootless-ubi@sha256:6979bbfb42b7d9aa83e4388b3e6146c2c26de27422efb6fbadcf69ce839cb317";
        autoStart = true;
        volumes = [
          "${config.mySystem.serviceData}/netbird:/config:rw"
        ];
        environmentFiles = [
          config.sops.templates."netbird-env".path
        ];
      };

      sops.templates = {
        "netbird-env".content = lib.generators.toKeyValue { } {
          NB_SETUP_KEY = config.sops.placeholder."network/netbirdToken";
        };
      };

      systemd.services."podman-netbird" = {
        restartTriggers = [
          config.sops.templates."netbird-env".path
        ];
      };
    };
}
