{
  pkgs,
  lib,
  pkgs-unstable,
  ...
}:
{
  imports = [
    ./common-cli.nix
  ];
  users.users.kdebre = {
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIMR5MeTKnY2McxkQKmnLnVjAgkBFQC2XvOI+Sxb/UymV 2025"
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIH03/nW+q46o6KJub00y6Oyvu9mTAGJvQeczu/oRr5B+ u0_a256@localhost"
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIJaRoWDLUQ6metfeLj5xHk4Q24Em+/v6WoyKwqJKirVr u0_a118@localhost"
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIJ9Y7KCg1j193UzOQwX7d/vkF2pzKC2tbip2HEgyml++ kdebre@google-trogdor"
    ];
  };
  services.openssh.settings = {
    StreamLocalBindUnlink = true;
    X11Forwarding = true;
  };
  services.xserver.enable = true;
  users.users.kdebre.extraGroups = [ "headscale" ];
  users.users.caddy.extraGroups = [ "copyparty" ];
  environment.systemPackages = with pkgs; [
    # texliveFull
    go
    hugo
    ethtool
  ];

  nix.settings.trusted-users = [ "kdebre" ];

  # services.syncthing.enable = true;
  #     pihole-ftl.enable = false;
  #     pihole-web = {
  #       enable = false;
  #       ports = [ 2346 ];
  #     };

  services = {
    nginx.virtualHosts."romm.kalebdebre.de" = {
      listen = [
        {
          addr = "127.0.0.1";
          port = 8083;
        }
      ];
    };
    romm = {
      enable = true;
      listenAddress = "127.0.0.1";
      port = 8082; # API
      nginx = {
        enable = true;
        virtualHost = "romm.kalebdebre.de";
      };
      extraEnvironment = {
        ROMM_BASE_URL = "https://romm.kalebdebre.de";
        ROMM_SESSION_SECURE_COOKIE = "true";
      };
    };
    actual = {
      enable = true;
      openFirewall = true;
      settings = {
        hostname = "127.0.0.1";
        port = 3001;
      };
    };
    goeland = {
      enable = false;
      schedule = "weekly";
      settings = {
        run-at-startup = false;
        email = {
          include-header = false;
          host = "smtp.web.de";
          port = 587;
          username = "kalebdebre";
          password_file = /home/kdebre/bjuelds/secrets/.secret-goeland; # ../../secrets/.secret-goeland; MOVE TO /RUN
        };
        sources = {
          smartwatch = {
            url = "https://www.mydealz.de/rss/gruppe/smartwatch";
            type = "feed";
          };
          smartphone = {
            url = "https://www.mydealz.de/rss/gruppe/smartphone";
            type = "feed";
          };
          merge = {
            type = "merge";
            sources = [
              "smartwatch"
              "smartphone"
            ];
            filters = [ "combine" ];
          };
        };
        pipes = {
          mydealz = {
            disabled = false;
            source = "merge";
            destination = "email";
            email_from = "kalebdebre@web.de"; # 1901"mydealz <nicht-antworten@mydealz.de>";
            email_to = [
              "debre@t-online.de"
            ];
          };
        };
      };
    };
    gitea = {
      enable = true;
      settings.server.ROOT_URL = "http://vps:3000";
    };
    trilium-server = {
      enable = true;
      port = 8394;
      host = "127.0.0.1";
    };
    copyparty = {
      enable = true;
      user = "kdebre";
      settings = {
        i = "100.64.0.9";
        p = [ 3923 ];
        allow-csrf = true;
        daw = true;
      };
      accounts = {
        kdebre.passwordFile = "/home/kdebre/bjuelds/secrets/.secret-copyparty-kdebre"; # MOVE TO /RUN
      };
      volumes = {
        "/" = {
          path = "/srv";
          access = {
            rwmd = [ "kdebre" ];
          };
        };
        # "/share" = {
        #   path = "/srv/copyparty/share";
        #   access = {
        #     g = [ ];
        #   };
        # };
      };
    };
    anki-sync-server = {
      enable = false;
      openFirewall = true;
      port = 27701;
      address = "100.64.0.9";
      users = [
        {
          username = "kdebre";
          passwordFile = /home/kdebre/bjuelds/secrets/.secret-anki;
        }
      ];
    };
    # uptime-kuma = {
    #   enable = true;
    #   settings = {
    #     HOST = "100.64.0.4";
    #     PORT = "3001";
    #   };
    # };
    vaultwarden = {
      enable = true;
      config = {
        DOMAIN = "https://vaultwarden.kalebdebre.de";
        ROCKET_ADDRESS = "127.0.0.1";
        ROCKET_PORT = 8222;
        ROCKET_LOG = "critical";
      };
    };
    tailscale.useRoutingFeatures = lib.mkForce "both";
    headscale = {
      enable = true;
      # package = pkgs-unstable.headscale;
      # user = "kdebre";
      address = "127.0.0.1";
      port = 8080;
      settings = {
        server_url = "https://tailscale.kalebdebre.de";
        dns = {
          magic_dns = true;
          base_domain = "magicdns.ts.net";
          # extra_records = ''
          #   [ {
          #     name = "jellyfin.kalebdebre.de";
          #     type = "A";
          #     example = "100.64.0.5:8096";
          #   } ]
          # '';
          nameservers.global = [
            "9.9.9.9"
            "149.112.112.112"
          ];
          override_local_dns = true; # default
          # noise.private_key_path = "/var/lib/headscale/noise_private.key";
        };
        policy = {
          mode = "file";
          path = pkgs.writeText "policy.json" (
            builtins.toJSON {
              tagOwners = {
                "tag:relay" = [ "kdebre@" ];
              };
              grants = [
                {
                  src = [ "*" ];
                  dst = [ "*" ];
                  ip = [ "*" ];
                }
                {
                  src = [ "*" ];
                  dst = [ "tag:relay" ];
                  app = {
                    "tailscale.com/cap/relay" = [ ];
                  };
                }
              ];
            }
          );
        };
      };
    };
    wastebin = {
      enable = true;
      settings = {
        WASTEBIN_ADDRESS_PORT = "127.0.0.1:8088";
        WASTEBIN_BASE_URL = "https://pastebin.kalebdebre.de";
      };
    };
    searx = {
      enable = false;
      settings = {
        server.port = 8888;
        server.bind_address = "100.64.0.9";
        server.limiter = false;
        server.secret_key = "wofür???";
        search.autocomplete = "duckduckgo";
        search.default_lang = "de-DE";
        search.formats = [
          "html"
          "json"
        ];
      };
    };

    caddy = {
      enable = true;
      # extraConfig = ''
      #   (tailnet_only) {
      #     @blocked not remote_ip 100.64.0.0/10
      #     respond @blocked "forbidden" 403
      #   }
      # '';
      virtualHosts = {
        "kalebdebre.de".extraConfig = ''
          reverse_proxy localhost:1313
        '';
        "copyparty.kalebdebre.de".extraConfig = ''
          root * /srv/copyparty/share
          file_server
        '';
        "tailscale.kalebdebre.de".extraConfig = ''
          reverse_proxy localhost:8080
        '';
        "pastebin.kalebdebre.de".extraConfig = ''
          reverse_proxy  localhost:8088
        '';
        "trilium.kalebdebre.de".extraConfig = ''
          reverse_proxy  localhost:8394
        '';
        "vaultwarden.kalebdebre.de".extraConfig = ''
          reverse_proxy  localhost:8222{
          header_up X-Real-IP {remote_host}
          }
        '';
        "actual.kalebdebre.de".extraConfig = ''
          reverse_proxy  localhost:3001
        '';
        "romm.kalebdebre.de".extraConfig = ''
          encode zstd gzip
          header {
            Strict-Transport-Security "max-age=31536000;"
            X-XSS-Protection "1; mode=block"
            X-Frame-Options "SAMEORIGIN"
            X-Robots-Tag "noindex, nofollow"
            -Server
            -X-Powered-By
          }
          reverse_proxy localhost:8083
        '';
        ####
        "jellyfin.kalebdebre.de".extraConfig = ''
          reverse_proxy htpc:8096
        '';
      };
    };
  };
  # Tailscale UDP throughput optimizations for subnet router / exit node
  # Requires Tailscale >= 1.54 and Linux kernel >= 6.2
  # https://tailscale.com/kb/1320/performance-best-practices#linux-optimizations-for-subnet-routers-and-exit-nodes
  systemd.services.tailscale-ethtool-offload = {
    description = "Apply Tailscale UDP GRO offload settings for subnet router / exit node";
    after = [ "network-online.target" ];
    wants = [ "network-online.target" ];
    wantedBy = [ "multi-user.target" ];
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
      ExecStart = "${pkgs.ethtool}/bin/ethtool --features eth0 rx-udp-gro-forwarding on rx-gro-list off";
    };
  };

  networking = {
    hostName = "vps";
    firewall.allowedTCPPorts = [
      80
      443
      3000 # gitea
      # 3001 # actual
      3923 # copyparty
      # 8222 # vaultwarden
      # 8394 # trilium
      8888 # searx
    ];

    nameservers = [
      "9.9.9.9"
      "149.112.112.112"
    ];
    interfaces.eth0 = {
      ipv4.addresses = [
        {
          address = "82.39.212.95";
          prefixLength = 24;
        }
      ];
      # ipv6.addresses = [{
      #   address = "2a0f:85c1:b73:7d::a";
      #   prefixLength = 64;
      # }];
    };
    defaultGateway = {
      address = "82.39.212.1";
      interface = "eth0";
    };
    # defaultGateway6 = {
    #   address = "2a0f:85c1:b73::1";
    #   interface = "eth0";
    # };
  };

  disko.devices = {
    disk.main = {
      type = "disk";
      device = "/dev/vda";
      content = {
        type = "gpt";
        partitions = {
          boot = {
            name = "boot";
            size = "1M";
            type = "EF02"; # BIOS boot partition — critical for GRUB legacy embedding
          };
          esp = {
            name = "ESP";
            size = "500M";
            type = "EF00";
            content = {
              type = "filesystem";
              format = "vfat";
              mountpoint = "/boot";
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
                # Subvolume name is the same as the mountpoint
                "/home" = {
                  mountOptions = [ "compress=zstd" ];
                  mountpoint = "/home";
                };
                "/nix" = {
                  mountOptions = [
                    "compress=zstd"
                    "noatime"
                  ];
                  mountpoint = "/nix";
                };
                "/swap" = {
                  mountpoint = "/.swapvol";
                  mountOptions = [ "noatime" ];
                  swap = {
                    swapfile.size = "4G";
                  };
                };
              };
            };
          };
        };
      };
    };
  };
  boot.loader = {
    systemd-boot.enable = lib.mkForce false;
    grub = {
      enable = true;
      efiSupport = false;
      # device = "/dev/vda";
    };
  };
  boot.initrd.availableKernelModules = [
    "ata_piix"
    "uhci_hcd"
    "virtio_pci"
    "virtio_scsi"
    "ahci"
    "sr_mod"
    "virtio_blk"
  ];
  boot.initrd.kernelModules = [ "dm-snapshot" ];
  boot.kernelModules = [ "kvm-amd" ];
  boot.kernelParams = [ "nomodeset" ];
  system.stateVersion = "24.11";

}
