{
  flake.modules.nixos.homelab-containers-dockhand =
    { config, lib, ... }:

    {
      systemd.tmpfiles.rules = [
        "d ${config.mySystem.serviceData}/dockhand 0755 homelab homelab -"
      ];

      virtualisation.oci-containers.containers.dockhand = {
        image = "docker.io/fnsys/dockhand:v1.0.61@sha256:c6ea8aaa6e07625af5eedc4ccabd69527ae7e76e13c6afe25e38c4819cd96f80";
        autoStart = true;
        volumes = [
          "/var/run/podman/podman.sock:/var/run/docker.sock:ro"
          "${config.mySystem.serviceData}/dockhand:/app/data:rw,U"
        ];
        labels = {
          "traefik.enable" = "true";
          "traefik.http.routers.dockhand.entryPoints" = "websecure";
          "traefik.http.routers.dockhand.rule" = "Host(`dockhand.${config.domain}`)";
        };
      };
    };
}
