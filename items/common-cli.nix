{
  config,
  pkgs,
  pkgs-unstable,
  ...
}:
{
  # home.stateVersion = "24.11";
  home.stateVersion = "26.11";

  programs.home-manager.enable = true;
  home = {
    username = "kdebre";
    homeDirectory = "/home/kdebre";
    packages = with pkgs; [
      himalaya
      isd
      ncdu
      clock-rs
      librespeed-cli
      powershell
      #################
      neovim
      tree-sitter
      nil
      nixfmt
      lua-language-server
      stylua
      nodejs
      ripgrep
      gcc
      unzip # lazy
      sqlite # codecompanion
      copilot-language-server # copilo.lua
      #######################################
      # pkgs-unstable.github-copilot-cli
      # pkgs-unstable.openspec
      pkgs-unstable.pi-coding-agent
      pkgs-unstable.deepseek-harness
    ];
    sessionVariables = {
      EDITOR = "nvim";
      VISUAL = "nvim";
    };
  };

  # accounts.email.accounts."tu-darmstadt.de" = {
  #   primary = true;
  #   address = "kaleb.debre@tu-darmstadt.de";
  #   realName = "Kaleb Debre";
  #   userName = "kt91koru";
  #   imap = {
  #     host = "mail.tu-darmstadt.de";
  #     port = 993;
  #     tls.enable = true;
  #   };
  #   smtp = {
  #     host = "smtp.tu-darmstadt.de";
  #     port = 465;
  #     tls.enable = true;
  #   };
  #   # signature.command = /home/kdebre/repos/dotfiles/Signatur_Arbeit.html;
  #   thunderbird.enable = true;
  #   himalaya.enable = true;
  #   himalaya.settings = {
  #     default = true;
  #     email = "kaleb.debre@tu-darmstadt.de";
  #     display-name = "Kaleb Debre";
  #
  #     backend.type = "imap";
  #     backend.host = "mail.tu-darmstadt.de";
  #     backend.port = 993;
  #     backend.login = "kt91koru";
  #     backend.encryption.type = "tls";
  #     backend.auth.type = "password";
  #     backend.auth.keyring = "tu-darmstadt";
  #
  #     message.send.backend.type = "smtp";
  #     message.send.backend.host = "smtp.tu-darmstadt.de";
  #     message.send.backend.port = 465;
  #     message.send.backend.login = "kt91koru";
  #     message.send.backend.encryption.type = "tls";
  #     message.send.backend.auth.type = "password";
  #     message.send.backend.auth.keyring = "tu-darmstadt";
  #   };
  # };

  programs = {
    # distrobox.enable = true;
    # himalaya.enable = true;
    git = {
      enable = true;
      package = pkgs.gitMinimal;
      settings = {
        pull.rebase = true;
        core.fileMode = false;
        user = {
          email = "kalebdebre@web.de";
          name = "Kaleb Debre";
        };
      };
    };
    # neovim = {
    #   enable = true;
    #   defaultEditor = true;
    #   extraPackages = with pkgs; [
    #     nil
    #     nixfmt
    #     lua-language-server
    #     stylua
    #     nodejs-slim
    #     ripgrep
    # copilot-language-server
    #   ];
    # };
    bat = {
      enable = true;
      config.style = "header";
    };
    fastfetch = {
      enable = true;
      settings = {
        logo = {
          padding = {
            top = 2;
          };
        };
        modules = [
          "title"
          "separator"
          "os"
          "host"
          "bios"
          "board"
          "kernel"
          "uptime"
          "packages"
          "shell"
          "display"
          "lm"
          "de"
          "wm"
          "cursor"
          "terminal"
          "terminalfont"
          {
            type = "cpu";
            showPeCoreCount = true;
            temp = true;
          }
          {
            type = "gpu";
            driverSpecific = true;
            temp = true;
          }
          "memory"
          "physicalmemory"
          "swap"
          "disk"
          {
            type = "physicaldisk";
            temp = true;
          }
          "battery"
          "localip"
          "break"
          "colors"
        ];
      };
    };
    htop = {
      enable = true;
      settings = {
        fields = with config.lib.htop.fields; [
          USER
          PERCENT_CPU
          M_RESIDENT
          STARTTIME
          ELAPSED
          COMM
        ];
        highlight_base_name = 1;
        color_scheme = 6;
        hide_userland_threads = 1;
        show_program_path = 0;
        show_cpu_frequency = 1;
        show_cpu_temperature = 1;
        sort_key = 39;
        sort_direction = -1;
        show_merged_command = 1;
        header_margin = 0;
        highlight_changes = 1;
        highlight_changes_delay_secs = 5;
      }
      // (
        with config.lib.htop;
        leftMeters [
          (bar "CPU")
          (bar "AllCPUs2")
          (bar "MemorySwap")
        ]
      )
      // (
        with config.lib.htop;
        rightMeters [
          (text "DateTime")
          (text "Hostname")
          (text "System")
          (text "Uptime")
          (text "DiskIO")
          (text "NetworkIO")
        ]
      );
    };
    lazygit.enable = true;
    tealdeer.enable = true;
    yazi = {
      enable = true;
      enableFishIntegration = true;
    };
    zellij = {
      enable = true;
    };
    zoxide = {
      enable = true;
      enableFishIntegration = true;
    };
    eza.enable = true;
    fish = {
      enable = true;
      shellAliases = {
        ls = "eza -lg";
        ll = "eza -lgT";
        lD = "eza -lgTD";
        lL = "eza -lgTDL=";
        sc = "systemctl";
        jc = "journalctl";
        lsblk = "lsblk --fs";
      };
      functions = {
        listpackages = "nix-store --query --requisites /run/current-system";
        listapplications = "echo '/etc/profiles/per-user/kdebre/share:/run/current-system/sw/share' | tr ':' '\\n' | sort | uniq | xargs -I {} find {} -name '*.desktop'";
        listbinaries = "ls -1 /etc/profiles/per-user/kdebre/bin /run/current-system/sw/bin | sort | uniq";
      };
    };
  };
}
