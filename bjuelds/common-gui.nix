{ pkgs, ... }: {

  environment.pathsToLink = [
    "/share/applications"
    "/share/xdg-desktop-portal"
  ]; # screencast fix
  # services #
  services.gnome.gnome-keyring.enable = true;
  services.seatd.enable = true;
  services.gvfs.enable = true;
  services.udisks2.enable = true; # to enable automounting
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    pulse.enable = true;
    # jack.enable = true;
    wireplumber.enable = true;
  };
  services.dbus.implementation = "broker";
  services.greetd = {
    enable = true;
    restart = false;
    settings = rec {
      initial_session = {
        command = "${pkgs.uwsm}/bin/uwsm start default";
        user = "kdebre";
      };
      default_session = initial_session;
    };
  };
  nixpkgs.config.permittedInsecurePackages = [
    "electron-40.10.5"
    # "frefox-esr-140-unwrapped"
    # "frefox-esr-140"
    # "firefox-esr-140-bin-unwrapped"
    # "firefox-esr-140-bin-unwrapped-140.17.0esr"
  ];
  # Securtiy #
  security.pam.services.swaylock = { };
  security.polkit.enable = true;
  security.soteria.enable = true; # polkit agent for wayland
  security.rtkit.enable = true;

  xdg.terminal-exec = {
    enable = true;
    settings.default = [ "foot.desktop" ];
  };

  fonts.packages = with pkgs; [
    nerd-fonts.jetbrains-mono
    noto-fonts
    noto-fonts-cjk-sans
    noto-fonts-color-emoji
  ];

  programs.dconf.enable = true; # needed for GTK

  programs.uwsm = {
    enable = true;
    waylandCompositors = {
      wayfire = {
        prettyName = "Wayfire";
        comment = "Wayfire compositor managed by UWSM";
        binPath = "/etc/profiles/per-user/kdebre/bin/wayfire";
      };
    };
  };

  i18n.inputMethod = {
    type = "fcitx5";
    enable = true;
    fcitx5 = {
      waylandFrontend = true;
      addons = with pkgs; [
        rime-data
        fcitx5-gtk # alternatively, kdePackages.fcitx5-qt
        fcitx5-rime
        fcitx5-m17n
      ];
    };
  };
}
