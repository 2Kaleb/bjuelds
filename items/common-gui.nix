{ pkgs, pkgs-unstable, ... }:
{

  home.packages = with pkgs; [
    brightnessctl
    slurp
    grim
    wl-clipboard
    wlr-randr
    wofi-emoji
    pwvucontrol
    catppuccin-cursors.latteDark
    nemo
    gnome-disk-utility
    kdePackages.ark
    networkmanagerapplet
    qimgv
    thunderbird
    ungoogled-chromium
    pkgs-unstable.karere
    mousam
    pkgs-unstable.equibop
    bitwarden-desktop
    # ladybird
    librewolf
  ];

  wayland.windowManager = {
    wayfire = {
      enable = true;
      systemd.enable = true;
      # plugins = with wayfirePlugins; [
      #   wcm
      #   wf-shell
      #   wayfire-plugins-extra
      # ];
      wf-shell = {
        enable = true;
        settings.background = {
          image = "/etc/nixos/items/wallpaper";
          preserve_aspect = 0;
          cycle_timeout = 3600;
          randomize = 1;
        };
      };
      settings = {
        autostart = {
          autostart_wf_shell = false;
          wf_background = "wf-background";
          wf_autostart = "fish ~/.wayfire-autostart.fish";
        };
        core = {
          plugins = "alpha animate autostart command cube expo fast-switcher foreign-toplevel grid gtk-shell idle invert input-method-v1 move oswitch preserve-output place resize scale session-lock shortcuts-inhibit simple-tile switcher vswipe vswitch wayfire-shell window-rules wm-actions wobbly wrot zoom";
          close_top_view = "<super> KEY_C";
        };
        command = {
          binding_launcher = "<super> KEY_S";
          binding_sleep = "<super> <shift> KEY_X";
          binding_lock = "<super> KEY_X";
          binding_wallpaper = "<super> KEY_W";
          binding_logout = "<super> <shift> KEY_Q";
          binding_reboot = "<super> <shift> KEY_R";
          binding_screenshot = "<super> <shift> KEY_S";
          binding_poweroff = "<super> <shift> KEY_P";
          binding_terminal = "<super> KEY_ENTER";
          binding_filemanager = "<super> KEY_E";
          binding_emoji = "<super> KEY_DOT";
          command_launcher = "fuzzel";
          command_lock = "swaylock";
          command_sleep = "systemctl sleep";
          command_logout = "uwsm stop";
          command_reboot = "systemctl reboot";
          command_screenshot = ''sleep 1;grim -g "$(slurp -d)" - | wl-copy'';
          command_poweroff = "systemctl poweroff";
          command_terminal = "foot";
          command_filemanager = "nemo";
          command_emoji = "wofi-emoji";
          command_wallpaper = "wf-background";
        };
        expo.toggle = "<super>";
        input = {
          xkb_layout = "de";
          scroll_method = "edge";
          natural_scroll = true;
          mouse_cursor_speed = 1.0;
          touchpad_cursor_speed = 1.0;
          cursor_theme = "catppuccin-latte-dark-cursors";
          cursor_size = 48;
        };
        simple-tile.tile_by_default = "all";
        vswitch = {
          binding_1 = "<super> KEY_1";
          binding_2 = "<super> KEY_2";
          binding_3 = "<super> KEY_3";
          binding_4 = "<super> KEY_4";
          binding_5 = "<super> KEY_5";
          binding_6 = "<super> KEY_6";
          binding_7 = "<super> KEY_7";
          binding_8 = "<super> KEY_8";
          binding_9 = "<super> KEY_9";
          binding_down = "<super> KEY_J";
          binding_up = "<super> KEY_K";
          binding_left = "<super> KEY_H";
          binding_right = "<super> KEY_L";
          binding_last = "<super> KEY_TAB";
          with_win_down = "<super> <shift> KEY_J";
          with_win_up = "<super> <shift> KEY_K";
          with_win_left = "<super> <shift> KEY_H";
          with_win_right = "<super> <shift> KEY_L";
          with_win_1 = "<super> <shift> KEY_1";
          with_win_2 = "<super> <shift> KEY_2";
          with_win_3 = "<super> <shift> KEY_3";
          with_win_4 = "<super> <shift> KEY_4";
          with_win_5 = "<super> <shift> KEY_5";
          with_win_6 = "<super> <shift> KEY_6";
          with_win_7 = "<super> <shift> KEY_7";
          with_win_8 = "<super> <shift> KEY_8";
          with_win_9 = "<super> <shift> KEY_9";
        };
        window-rules = {
          # zed = ''on created if title contains "zed" start_on_output "HDMI-A-1"'';
        };
      };
    };
  };

  programs = {
    chromium = {
      enable = true;
      # commandLineArgs = [
      #   "--enable-features=UseOzonePlatform"
      #   "--ozone-platform=wayland"
      #   "--enable-wayland-ime"
      #   "--wayland-text-input-version=3"
      # ];
      package = pkgs.ungoogled-chromium;
    };
    foot =
      let
        foot-theme = pkgs.fetchurl {
          url = "https://codeberg.org/dnkl/foot/raw/branch/releases/1.26/themes/kitty";
          hash = "sha256-ZvzTg8gF4wrNDKR2hsUda2jhImouhfSKY5rAqBLyUmQ=";
        };
      in
      {
        enable = true;
        server.enable = false;
        settings = {
          main = {
            font = "JetBrainsMonoNFM-Regular:size=8";
            include = "${foot-theme}";
          };
          colors-dark.alpha = 0.7;
        };
      };
    # thunderbird.enable=true;
    swaylock = {
      enable = true;
      settings = {
        color = "000000";
        daemonize = true;
      };
    };
    fuzzel.enable = true;
    sioyek = {
      enable = true;
    };
    zed-editor = {
      enable = true;
      extraPackages = with pkgs; [
        zed-discord-presence
        copilot-language-server
        nodejs
        # ruff
        # ty
      ];
      extensions = [
        "nix"
        "discord-presence"
        "latex"
      ];
    };
    anki = {
      enable = true;
      profiles."kdebre" = {
        default = true;
        sync = {
          syncMedia = true;
          url = "http://vps:27701";
          username = "kdebre";
        };
      };
    };
  };

  services = {
    # gnome-keyring = {
    #   enable = true;
    #   components = [ "secrets" ];
    # };
    fnott = {
      enable = true;
      settings = {
        main = {
          default-timeout = 2;
        };
      };
    };
    swayidle = {
      enable = true;
      timeouts = [
        {
          timeout = 600;
          command = "${pkgs.swaylock}/bin/swaylock";
        }
      ];
    };
    shikane.enable = true;
  };
  gtk = {
    enable = true;
    # colorScheme = null;
    iconTheme = {
      package = pkgs.tela-icon-theme;
      name = "tela-light";
    };
    # theme = {
    # package = pkgs.graphite-gtk-theme;
    # name = "default";
    # };
    cursorTheme = {
      name = "catppuccin-latte-dark-cursors";
      size = 48;
    };
  };
  xdg = {
    enable = true;
    portal = {
      enable = true;
      extraPortals = with pkgs; [
        xdg-desktop-portal-wlr
        xdg-desktop-portal-gtk
        gnome-keyring
      ];
      config = {
        common = {
          default = [ "gtk" ];
          "org.freedesktop.impl.portal.ScreenCast" = [ "wlr" ];
          "org.freedesktop.impl.portal.Screenshot" = [ "wlr" ];
          "org.freedesktop.impl.portal.Secret" = [ "gnome-keyring" ];
        };
      };
    };
  };
}
