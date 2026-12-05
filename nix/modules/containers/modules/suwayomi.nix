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
        image = "ghcr.io/suwayomi/suwayomi-server:v2.4.2512@sha256:27dd1b51c0497b8ed4ed7c22f8564483990ce04b376cacb73eab419e80022b75";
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
