{ pkgs,moonshine,... }:
{
  imports=[
    moonshine.nixosModules.default
  ];
  users.users.kdebre.extraGroups = [
      moonshine];
   services.moonshine = {
    enable = true;

    # The user whose applications you want to stream.
    user = "kdebre";
    # Only needed when the user's uid is not declared in your
    # configuration. Check with `id -u alice`.
    uid = 1000;

    # Opens the GameStream ports. Only do this on a LAN or VPN-facing
    # firewall. See Security in the main README.
    openFirewall = true;

    # Everything from the Configuration section of the main README goes
    # here, written as nix instead of TOML.
    settings = {
      application = [
        {
          title = "Steam";
          command = [
            "/run/current-system/sw/bin/steam"
            "steam://open/bigpicture"
          ];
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
  programs.corectrl.enable = true;
  # services.hardware.openrgb.enable = true;
  services.sunshine = {
    enable = false;
    openFirewall = true;
    capSysAdmin = true;
    settings = {
      system_tray = false;
      capture = "wlr";
      encoder = "vaapi";
    };
    applications = {
      apps = [
        # {
        #   name = "Desktop";
        #   image-path = "desktop.png";
        # }
        {
          name = "1";
          detached = [
            # "setsid steam steam://open/bigpicture"
            "setsid steam steam://open/bigpicture" # -tenfoot"
          ];
          image-path = "steam.png";
        }
        {
          name = "2";
          detached = [
            # "setsid steam steam://open/bigpicture"
            "setsid steam ${pkgs.steam}/bin/steam -tenfoot"
          ];
          image-path = "steam.png";
        }
      ];
    };
  };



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
