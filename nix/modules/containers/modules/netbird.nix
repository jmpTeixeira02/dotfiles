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
        image = "ghcr.io/netbirdio/netbird:0.85.2-rootless-ubi@sha256:8de88fb2bbbfb01354a3c050637a35fbc8cc181d5ece5443cadb4b149a998533";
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
