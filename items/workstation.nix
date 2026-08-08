{ pkgs, pkgs-unstable, ... }:

{
  imports = [
    ./common-cli.nix
    ./common-gui.nix
  ];

  home.packages = with pkgs; [
    pdfsam-basic
    pkgs-unstable.zotero
    pkgs-unstable.zoom-us
    gimp
    libreoffice
    onlyoffice-desktopeditors
    xournalpp
    rnote
    miktex
    obsidian
    trilium-desktop
    pympress
    typst
    losslesscut-bin
    uxplay
    pdfpc
    marktext
    pkgs-unstable.opencode
    pkgs-unstable.pi-coding-agent
  ];

  services.shikane.settings.profile = [
    {
      name = "workstation";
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
