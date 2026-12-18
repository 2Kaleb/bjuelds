{
  pkgs,
  pkgs-unstable,
  pkgs-yamtrack,
  ...
}:

{
  imports = [
    ./common-cli.nix
  ];
  users.users.kdebre = {
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIMR5MeTKnY2McxkQKmnLnVjAgkBFQC2XvOI+Sxb/UymV 2025"
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIGtNV56xAAEhtszRGcqF+lqoMb30tMXyRSLzjbsqD1kD nolimithost" # htpc <-- vps
    ];
  };
  environment.systemPackages = with pkgs; [
    intel-gpu-tools
    nvtopPackages.intel
    fzf
    mediainfo
    czkawka
  ];
  networking = {
    hostName = "htpc";
    firewall.allowedTCPPorts = [
      8111 # shoko
      8901 # tuliprox
      28981 # paperless
      80 # yamtrack
    ];
  };

  users.users.kdebre = {
    extraGroups = [
      "media"
    ];
  };

  hardware.graphics = {
    enable = true;
    extraPackages = with pkgs; [
      # intel-media-sdk # causes EOL error, or  vpl-gpu-rt for QSV
      intel-compute-runtime-legacy1 # intel-ocl?
      intel-media-driver
    ];
  };
  environment.sessionVariables = {
    LIBVA_DRIVER_NAME = "iHD";
  };

  # swapDevices = [
  #   {
  #     device = "/var/lib/swapfile";
  #     size = 8 * 1024;
  #   }
  # ];
  fileSystems = {
    # "/" = {
    #   device = "/dev/disk/by-id/ata-INTENSO_FD07075B1E1200145487-part2";
    #   fsType = "ext4";
    # };
    # "/boot" = {
    #   device = "/dev/disk/by-id/ata-INTENSO_FD07075B1E1200145487-part1";
    #   fsType = "vfat";
    #   options = [
    #     "fmask=0077"
    #     "dmask=0077"
    #   ];
    # };
    "/srv/media" = {
      device = "/dev/disk/by-id/ata-ST4000DM004-2CV104_ZFN1QPHY";
      fsType = "btrfs";
      options = [
        "subvol=media"
        "compress=zstd:3"
      ];
    };
  };
  disko.devices = {
    disk.main = {
      type = "disk";
      device = "/dev/disk/by-id/ata-INTENSO_FD07075B1E1200145487";
      content = {
        type = "gpt";
        partitions = {
          esp = {
            name = "ESP";
            size = "500M";
            type = "EF00";
            content = {
              type = "filesystem";
              format = "vfat";
              mountpoint = "/boot";
              mountOptions = [ "umask=0077" ];
            };
          };
          root = {
            size = "100%";
            content = {
              type = "btrfs";
              extraArgs = [ "-f" ]; # Override existing partition
              subvolumes = {
                "/root" = {
                  mountpoint = "/";
                  mountOptions = [ "compress=zstd" ];
                };
                "/nix" = {
                  mountpoint = "/nix";
                  mountOptions = [
                    "compress=zstd"
                    "noatime"
                  ];
                };
                "/swap" = {
                  mountpoint = "/.swapvol";
                  mountOptions = [ "noatime" ];
                  swap = {
                    swapfile.size = "8G";
                  };
                };
              };
            };
          };
        };
      };
    };
  };

  boot = {
    # kernelParams = [ "i915.enable_guc=2" ];
    kernelModules = [ "kvm-intel" ];
    initrd.availableKernelModules = [
      "xhci_pci"
      "ahci"
      "nvme"
      "usb_storage"
      "sd_mod"
    ];
  };

  system.stateVersion = "24.05";

  users.groups.media = { };
  # systemd.services.shoko.serviceConfig.SupplementaryGroups = "media";

  virtualisation.oci-containers = {
    containers.tuliprox = {
      image = "ghcr.io/euzu/tuliprox-alpine:latest";
      user = "1000:1000"; # kdebre:media
      # podman.user = "kdebre";
      # pull = "newer";
      environment = {
        TZ = "Europe/Berlin";
      };
      workdir = "/app";
      ports = [
        "100.64.0.15:8901:8901"
        "100.64.0.15:5004:5004"
      ];
      volumes = [
        "/var/lib/tuliprox/config:/app/config"
        "/var/lib/tuliprox/data:/app/data"
        "/var/lib/tuliprox/backup:/app/backup"
        "/var/lib/tuliprox/downloads:/app/downloads"
        "/var/lib/tuliprox/cache:/app/cache"
      ];
    };
    containers.shoko = {
      image = "ghcr.io/shokoanime/server:latest";
      # user = "1000:1000"; # kdebre:media
      # podman.user = "kdebre";
      # pull = "newer";
      environment = {
        PUID = "1000";
        PGID = "1000";
        SHOKO_PORT = "8111";
        TZ = "Europe/Berlin";
      };
      ports = [
        "100.64.0.15:8111:8111"
      ];
      volumes = [
        "/var/lib/shoko:/home/shoko/.shoko"
        "/srv/media/anime:/mnt/anime"
      ];
    };
  };
  # sourceSettings = {
  #   sources = [
  #     {
  #       inputs = [
  #         {
  #           name = "iptv-org-ethiopia";
  #           type = "m3u";
  #           url = "https://iptv-org.github.io/iptv/countries/et.m3u";
  #         }
  #         {
  #           name = "iptv-org-germany";
  #           type = "m3u";
  #           url = "https://iptv-org.github.io/iptv/countries/de.m3u";
  #         }
  #         {
  #           name = "iptv-org-sports";
  #           type = "m3u";
  #           url = "https://iptv-org.github.io/iptv/categories/sports.m3u";
  #         }
  #       ];
  #       # inputs = [
  #       #   "iptv-org-ethiopia"
  #       #   "iptv-org-germany"
  #       #   "iptv-org-sports"
  #       # ];
  #
  #       targets = [
  #         {
  #           filter = "!all_channels!";
  #           name = "iptv-org";
  #           output = [ { type = "xtream"; } ];
  #         }
  #       ];
  #     }
  #   ];
  #   templates = [
  #     {
  #       name = "all_channels";
  #       value = ''Title ~ ".*"'';
  #     }
  #   ];
  # };
  # apiProxySettings = {
  #   server = [
  #     {
  #       host = "100.64.0.15";
  #       message = "Welcome to tuliprox";
  #       name = "default";
  #       port = 8901;
  #       protocol = "http";
  #       timezone = "Europe/Paris";
  #     }
  #     # {
  #     #   host = "tuliprox.mydomain.tv";
  #     #   message = "Welcome to tuliprox";
  #     #   name = "external";
  #     #   port = 443;
  #     #   protocol = "https";
  #     #   timezone = "Europe/Paris";
  #     # }
  #   ];
  #   user = [
  #     {
  #       credentials = [
  #         {
  #           # exp_date = 1672705545;
  #           # max_connections = 1;
  #           password = "secret1";
  #           proxy = "reverse";
  #           server = "default";
  #           # status = "Active";
  #           # token = "token1";
  #           username = "test1";
  #         }
  #       ];
  #       target = "iptv-org";
  #     }
  #   ];
  # };
  # };
  services = {
    yamtrack = {
      # use NixOS module from
      enable = true;
      package = pkgs-yamtrack.yamtrack;
      virtualHost = "yamtrack";
      environment = {
        REGISTRATION = "False";
        ADMIN_ENABLED = "True";
      };
    };
    # shoko = {
    #   enable = true;
    #   package = pkgs-unstable.shoko;
    #   webui = pkgs-unstable.shoko-webui;
    #   openFirewall = true;
    # };
    sonarr = {
      enable = true;
      package = pkgs-unstable.sonarr;
      group = "media";
      openFirewall = true;
    };
    radarr = {
      enable = true;
      package = pkgs-unstable.radarr;
      group = "media";
      openFirewall = true;
    };
    sabnzbd = {
      enable = true;
      package = pkgs-unstable.sabnzbd;
      group = "media";
      openFirewall = true;
    };
    jellyfin = {
      enable = true;
      package = pkgs-unstable.jellyfin;
      group = "media";
      openFirewall = true;
    };
    seerr = {
      enable = true;
      package = pkgs-unstable.seerr;
      openFirewall = true;
    };
    audiobookshelf = {
      enable = true;
      host = "100.64.0.15";
      # port=8000;
      openFirewall = true;
      group = "media";
    };
    bazarr = {
      enable = true;
      package = pkgs-unstable.bazarr;
      group = "media";
      openFirewall = true;
    };
    lidarr = {
      enable = true;
      openFirewall = true;
      group = "media";
    };
    jackett = {
      enable = true;
      group = "media";
      openFirewall = true;
    };
    # readarr = {
    #   enable = false;
    #   openFirewall = true;
    #   group = "media";
    # };
    # prowlarr = {
    #   enable = false;
    #   openFirewall = true;
    # };
    paperless = {
      enable = true;
      package = pkgs-unstable.paperless-ngx;
      address = "100.64.0.15";
      environmentFile = "/run/secrets/paperless";
      settings = {
        # PAPERLESS_SECRET_KEY="";
        PAPERLESS_ENABLE_NLTK = false;
      };
      # domain = "paperless.kalebdebre.de";
    };
    immich = {
      enable = true;
      package = pkgs-unstable.immich;
      group = "media";
      host = "100.64.0.15";
      openFirewall = true;
      machine-learning.enable = true;
      mediaLocation = "/srv/media/images";
      environment = {
        IMMICH_LOG_LEVEL = "verbose";
      };
    };
    qbittorrent = {
      enable = true;
      group = "media";
      openFirewall = true;
      webuiPort = 8088;
      serverConfig = {
        LegalNotice.Accepted = true;
        Preferences = {
          WebUI = {
            Username = "kdebre";
            Password_PBKDF2 = "@ByteArray(yCZAo0jXz+3gnkVdIkO/nw==:uIeS1ydnstl6iuGZpBbXiT8t+huhmnGfQoO3vqmIpaN3uez2Ct9ZQt5DUG97zhes20rZUQP5/pPHBVKUoTBcsA==)";
          };
        };
      };
    };
  };
}
