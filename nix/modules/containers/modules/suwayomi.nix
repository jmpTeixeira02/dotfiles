{
  flake.modules.nixos.homelab-containers-suwayomi =
    {
      pkgs,
      config,
      lib,
      ...
    }:

    {
      systemd.tmpfiles.rules = [
        "d ${config.mySystem.serviceData}/suwayomi 0755 homelab homelab -"
        "d ${config.mySystem.poolMount}/downloads/manga 0755 homelab homelab -"
      ];

      virtualisation.oci-containers.containers.suwayomi = {
        image = "ghcr.io/suwayomi/suwayomi-server:v2.4.2373@sha256:7e25953e143c890417d1e69426281c6e8e470cca208b1cbdca684e8236c2bb13";
        autoStart = true;
        volumes = [
          "${config.mySystem.poolMount}/downloads/manga:/home/suwayomi/.local/share/Tachidesk/downloads:rw"
          "${config.mySystem.serviceData}/suwayomi:/home/suwayomi/.local/share/Tachidesk:rw,U"
        ];
        ports = [
          "4568:4568"
        ];
        labels = {
          "traefik.enable" = "true";
          "traefik.http.routers.suwayomi.entryPoints" = "websecure";
          "traefik.http.routers.suwayomi.rule" = "Host(`suwayomi.${config.domain}`)";
        };
      };
    };
}
