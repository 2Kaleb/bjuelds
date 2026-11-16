{ pkgs, ... }:

{
  imports = [
    ./common-cli.nix
    ./common-gui.nix
    ./workstation.nix
    ./gaming.nix
  ];

  home.packages = with pkgs; [
    naps2
    immich-go
    ausweisapp
    fusee-nano
    bluetui
    nvtopPackages.amd
    teamviewer
    rustdesk
  ];

  services.shikane.settings.profile = [
    {
      name = "bjueld-of";
      output = [
        {
          enable = true;
          search = [ "m=XF240YU" ];
          mode = "2560x1440@143.856003Hz";
          position = "0,0";
          adaptive_sync = true;
        }
        {
          enable = true;
          search = [ "m=HP E202" ];
          position = "2560,0";
        }
      ];
    }
    {
      name = "bjueld-da";
      output = [
        {
          enable = true;
          search = [ "m=H27T22C" ];
          mode = "2560x1440@180Hz";
          position = "0,0";
          adaptive_sync = true;
        }
        {
          enable = true;
          search = [ "n=HDMI-A-1" ];
          position = "2560,0";
        }
      ];
    }
  ];
}
