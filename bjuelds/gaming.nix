{ pkgs, ... }:
{
  # imports = [
  #   moonshine.nixosModules.default
  # ];
  environment.systemPackages = with pkgs; [
    eden
    ryubing
  ];
  users.users.kdebre.extraGroups = [
    "moonshine"
    "gamemode"
  ];
  services.moonshine = {
    enable = true;
    user = "kdebre";
    # firewallInterfaces = [ "tailscale0" ];
    settings = {
      application = [
        {
          title = "Steam";
          command = [
            "steam"
            "steam://open/bigpicture"
          ];
          steam_integration = true;
          # stdout = "journal";
          # stderr = "journal";
          # pre_command = [
          #   [
          #     "wlr-randr --output HDMI-A-1 --off --output DP-1--off"
          #   ]
          # ];
          # post_command = [
          #   [
          #     "wlr-randr --output HDMI-A-1 --on --output DP-1--on"
          #   ]
          # ];
        }
        {
          title = "Jellyfin";
          command = [
            "${pkgs.jellyfin-desktop}/bin/jellyfin-desktop"
          ];
          # stdout = "journal";
          # stderr = "journal";
          # 	  pre_command = [["${pkgs.wlr-randr}/bin/wlr-randr" "--output" "HDMI-A-1" "--off" "--output" "DP-1" "--off"]];
          # post_command = [["${pkgs.wlr-randr}/bin/wlr-randr" "--output" "HDMI-A-1" "--on" "--output" "DP-1" "--on"]];
        }
      ];
    };
  };

  hardware.amdgpu = {
    overdrive = {
      enable = true;
      ppfeaturemask = "0xffffffff";
    };
  };
  services.lact.enable = true;

  # services.solaar.enable = true; # https://github.com/pwr-Solaar/Solaar
  services.ratbagd.enable = true;

  programs.gamemode.enable = true;
  programs.gamescope = {
    enable = true;
    capSysNice = true;
  };
  #gamescope --hdr-enabled --expose-wayland --backend drm --rt -steam -W 1920 -H 1080 -r 60 --mangoapp --fullscreen -- steam -bigfoot
  programs.steam = {
    enable = true;
    protontricks.enable = true;
    extraCompatPackages = with pkgs; [
      proton-ge-bin
      steamtinkerlaunch
    ];
    extraPackages = with pkgs; [
      gamescope
      protonplus
    ];
    # package = pkgs.steam.override {
    #   extraEnv = {
    # MANGOHUD = true;
    # OBS_VKCAPTURE = true;
    # ENABLE_VKBASALT = true;
    # };
    # };
  };

}
