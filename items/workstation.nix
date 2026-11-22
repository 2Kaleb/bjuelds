{ pkgs, pkgs-unstable, ... }:

{
  imports = [
    ./common-cli.nix
    ./common-gui.nix
  ];

  home.packages = with pkgs; [
    pkgs-unstable.pdfsam-basic
    pkgs-unstable.zotero
    pkgs-unstable.zoom-us
    gimp
    libreoffice
    pkgs-unstable.onlyoffice-desktopeditors
    xournalpp
    rnote
    # miktex
    obsidian
    pkgs-unstable.trilium-desktop
    # pympress
    # typst
    # losslesscut-bin
    # uxplay
    # pdfpc
    pkgs-unstable.marktext
    # dino
    webex
    evince
    # geogebra6
  ];

  services.shikane.settings.profile = [
    {
      name = "2-outputs";
      output = [
        {
          enable = true;
          search = [
            "m=EV2456"
          ];
          position = "0,0";
        }
        {
          enable = true;
          search = [
            "m=LEN LT2452pwC"
          ];
          position = "1920,0";
        }
      ];
    }
    {
      name = "3-outputs";
      output = [
        {
          enable = true;
          search = [
            "m=EV2456"
          ];
          position = "0,0";
        }
        {
          enable = true;
          search = [
            "m=LEN LT2452pwC"
          ];
          position = "1920,0";
        }
        {
          enable = true;
          search = [
            "m=ANMITE"
          ];
          position = "960,1200";
        }
      ];
    }
    {
      name = "laptop";
      output = [
        {
          enable = true;
          search = "n=eDP-1";
          position = "0,0";
        }
        {
          enable = true;
          search = [ "n=HDMI-A-1" ];
          position = "900,-1080";
        }
      ];
    }
  ];

}
