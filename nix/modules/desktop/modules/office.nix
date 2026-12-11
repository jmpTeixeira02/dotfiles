{
  flake.modules.homeManager.desktop-office =
    {
      inputs,
      pkgs,
      lib,
      ...
    }:
    {
      home.packages = with pkgs; [
        thunderbird
        obs-studio
        euro-office-desktopeditors
        qbittorrent
      ];
    };
}
