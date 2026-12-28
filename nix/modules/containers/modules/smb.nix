{
  flake.modules.nixos.homelab-containers-smb =
    {
      config,
      lib,
      ...
    }:

    {
      sops = {
        secrets = {
          "nas/user" = {
            sopsFile = ./secrets.yaml;
          };
          "nas/pass" = {
            sopsFile = ./secrets.yaml;
          };
        };
      };

      virtualisation.oci-containers.containers.smb = {
        image = "docker.io/dockurr/samba:4.25.4@sha256:ae1d2dc67d3d294aca50a54cba56f9a3b0bd3417089b006432b2bcb934673d93";
        autoStart = true;
        volumes = [
          "${config.mySystem.poolMount}:/storage:rw"
        ];
        environmentFiles = [
          config.sops.templates."smb-env".path
        ];
        ports = [
          "445:445"
        ];
      };

      networking.firewall.allowedTCPPorts = [
        445
      ];

      sops.templates = {
        "smb-env".content = lib.generators.toKeyValue { } {
          NAME = "NAS";
          USER = config.sops.placeholder."nas/user";
          PASS = config.sops.placeholder."nas/pass";
        };
      };

      systemd.services."podman-smb" = {
        restartTriggers = [
          config.sops.templates."smb-env".content
        ];
      };
    };
}
