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
        image = "ghcr.io/suwayomi/suwayomi-server:v2.4.2539@sha256:cdd2876a0c04ec42f9edccc7d6532109cbae4189c08d6de2b7bbc2ce55981e0d";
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
