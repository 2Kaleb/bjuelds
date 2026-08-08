{ pkgs, lib, pkgs-unstable, ... }: {
  imports = [ ./common-cli.nix ];
  users.users.kdebre = {
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIMR5MeTKnY2McxkQKmnLnVjAgkBFQC2XvOI+Sxb/UymV 2025"
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIH03/nW+q46o6KJub00y6Oyvu9mTAGJvQeczu/oRr5B+ u0_a256@localhost"
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIJaRoWDLUQ6metfeLj5xHk4Q24Em+/v6WoyKwqJKirVr u0_a118@localhost"
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIJ9Y7KCg1j193UzOQwX7d/vkF2pzKC2tbip2HEgyml++ kdebre@google-trogdor"
    ];
  };
  # services.mediawiki={
  #   enable=true;
  # };
  services.openssh.settings = { StreamLocalBindUnlink = true; };
  users.users.kdebre.extraGroups = [ "headscale" ];
  environment.systemPackages = with pkgs; [ go hugo ethtool ];

  nix.settings.trusted-users = [ "kdebre" ];

  # services.syncthing.enable = true;
  # services.fail2ban.enable = true;
  # services.nextcloud = {
  #   enable = true;
  #   hostName = "https://nextcloud.kalebdebre.de";
  #   config.dbtype = "sqlite";
  #   config.adminpassFile = "/home/kdebre/.nextcloud-adminpass";
  #   nginx.recommendedHttpHeaders = false;
  # };
  # services.moodle = {
  #   enable = true;
  #   initialPassword = "correcthorsebatterystaple";
  #   virtualHost = {
  #     hostName = "moodle.kalebdebre.de";
  #     listen = [{
  #       ip = "127.0.0.1";
  #       port = 7070;
  #       ssl = false;
  #     }];
  #   };
  # };
  #     pihole-ftl.enable = false;
  #     pihole-web = {
  #       enable = false;
  #       ports = [ 2346 ];
  #     };
  # plausible = {
  # enable = false;
  # server.baseUrl = "https://plausible.kalebdebre.de";
  # server.secretKeybaseFile = "/home/kdebre/.secret-plausible";
  # };

  services = {
    # glance.enable = true;
    # freshrss.enable = true;
    # miniflux.enable = true;
    # rss2email.enable = true;
    goeland = {
      enable = false;
      schedule = "24h";
      settings = {
        run-at-startup = true;
        email = {
          host = "smtp.web.de";
          port = 587;
          username = "kalebdebre";
          password_file = /home/kdebre/.secret-goeland;
        };
        sources = {
          mydealz = {
            url = "https://www.mydealz.de/rss/gruppe/smartwatch";
            type = "feed";
          };
        };
        pipes = {
          mydealz = {
            disabled = false;
            source = "mydealz";
            destination = "email";
            email_from =
              "kalebdebre@web.de"; # 1901"mydealz <nicht-antworten@mydealz.de>";
            email_to = [ "kalebdebre@web.de" "debre@t-online.de" ];
          };
        };
      };
    };
    # rsshub = {
    #   enable = true;
    # };
    gitea = {
      enable = true;
      settings = {
        # server.ROOT_URL = "https://gitea.kalebdebre.de";
        # server.HTTP_PORT = 3000;
      };
    };
    trilium-server = {
      enable = true;
      port = 8394;
      host = "127.0.0.1";
      noBackup = true;
    };
    gotify = {
      enable = true;
      environment = { GOTIFY_SERVER_PORT = 8001; };
    };
    copyparty = {
      enable = true;
      package = pkgs-unstable.copyparty-min; # -min
      user = "kdebre";
      settings = {
        i = "127.0.0.1";
        p = [ 3923 ];
        xff-hdr = "x-forwarded-for";
        xff-src = "127.0.0.1";
        rproxy = 1;
        allow-csrf = true;
        daw = true;
      };
      accounts = {
        kdebre.passwordFile = "/home/kdebre/.secret-copyparty-kdebre";
        Gast.passwordFile = "/home/kdebre/.secret-copyparty-Gast";
      };
      volumes = {
        "/" = {
          path = "/srv/public";
          access = { rwmd = [ "kdebre" ]; };
        };
        "/Gast" = {
          path = "/srv/public/Gast";
          access = { rwmd = [ "Gast" ]; };
        };
      };
    };
    anki-sync-server = {
      enable = true;
      openFirewall = true;
      port = 27701;
      address = "127.0.0.1";
      users = [{
        username = "kdebre";
        passwordFile = /home/kdebre/.secret-anki;
      }];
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
      package = pkgs-unstable.headscale;
      # user = "kdebre";
      # address = "127.0.0.1";
      # port = 443;
      settings = {
        server_url = "https://tailscale.kalebdebre.de";
        dns = {
          magic_dns = true;
          base_domain = "magicdns.ts.net";
          nameservers.global = [ "9.9.9.9" "149.112.112.112" ];
          override_local_dns = true; # default
          extra_records = [
            # { name = "tailscale.kalebdebre.de"; type = "A"; value = "100.64.0.4"; }
            {
              name = "kalebdebre.de";
              type = "A";
              value = "100.64.0.4";
            }
            {
              name = "tierlist.kalebdebre.de";
              type = "A";
              value = "100.64.0.4";
            }
            {
              name = "gitea.kalebdebre.de";
              type = "A";
              value = "100.64.0.4";
            }
            # { name = "rsshub.kalebdebre.de"; type = "A"; value = "100.64.0.4"; }
            {
              name = "trilium.kalebdebre.de";
              type = "A";
              value = "100.64.0.4";
            }
            {
              name = "pihole.kalebdebre.de";
              type = "A";
              value = "100.64.0.4";
            }

            {
              name = "copyparty.kalebdebre.de";
              type = "A";
              value = "100.64.0.4";
            }
            {
              name = "gotify.kalebdebre.de";
              type = "A";
              value = "100.64.0.4";
            }
            {
              name = "pastebin.kalebdebre.de";
              type = "A";
              value = "100.64.0.4";
            }
            {
              name = "anki.kalebdebre.de";
              type = "A";
              value = "100.64.0.4";
            }
            {
              name = "vaultwarden.kalebdebre.de";
              type = "A";
              value = "100.64.0.4";
            }
            {
              name = "searx.kalebdebre.de";
              type = "A";
              value = "100.64.0.4";
            }
            # { name = "uptime-kuma.kalebdebre.de"; type = "A"; value = "100.64.0.4"; }
            #########################################################################
            {
              name = "jellyfin.kalebdebre.de";
              type = "A";
              value = "100.64.0.15";
            }
            {
              name = "sonarr.kalebdebre.de";
              type = "A";
              value = "100.64.0.15";
            }
            {
              name = "radarr.kalebdebre.de";
              type = "A";
              value = "100.64.0.15";
            }
            {
              name = "bazarr.kalebdebre.de";
              type = "A";
              value = "100.64.0.15";
            }
            {
              name = "lidarr.kalebdebre.de";
              type = "A";
              value = "100.64.0.15";
            }
            {
              name = "readarr.kalebdebre.de";
              type = "A";
              value = "100.64.0.15";
            }
            {
              name = "prowlarr.kalebdebre.de";
              type = "A";
              value = "100.64.0.15";
            }
            {
              name = "seerr.kalebdebre.de";
              type = "A";
              value = "100.64.0.15";
            }
            {
              name = "sabnzbd.kalebdebre.de";
              type = "A";
              value = "100.64.0.15";
            }
            {
              name = "qbittorrent.kalebdebre.de";
              type = "A";
              value = "100.64.0.15";
            }
            {
              name = "audiobookshelf.kalebdebre.de";
              type = "A";
              value = "100.64.0.15";
            }
            {
              name = "immich.kalebdebre.de";
              type = "A";
              value = "100.64.0.15";
            }
            {
              name = "shoko.kalebdebre.de";
              type = "A";
              value = "100.64.0.15";
            }
            {
              name = "tuliprox.kalebdebre.de";
              type = "A";
              value = "100.64.0.15";
            }
            {
              name = "paperless.kalebdebre.de";
              type = "A";
              value = "100.64.0.15";
            }
          ];
        };
        # noise.private_key_path = "/var/lib/headscale/noise_private.key";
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
      enable = true;
      settings = {
        server.port = 8888;
        server.bind_address = "127.0.0.1";
        server.secret_key = "wofür???";
        search.autocomplete = "duckduckgo";
        search.default_lang = "de-DE";
      };
    };

    caddy = {
      # https://caddyserver.com/docs/caddyfile/directives/reverse_proxy#defaults
      enable = true;
      extraConfig = ''
        (tailnet_only) {
          @not_tailnet not remote_ip 100.64.0.0/10
          respond @not_tailnet 403
        }
      '';
      virtualHosts."tailscale.kalebdebre.de".extraConfig = ''
        reverse_proxy localhost:8080
      '';
      # virtualHosts."kalebdebre.de".extraConfig = ''
      #   root * /srv/website/public
      #   file_server
      # '';
      virtualHosts."kalebdebre.de".extraConfig = ''
        import tailnet_only
              reverse_proxy vps:1313
      '';
      # virtualHosts."tierlist.kalebdebre.de".extraConfig = ''
      #   root * /srv/tierlist
      #   file_server
      # '';
      virtualHosts."gitea.kalebdebre.de".extraConfig = ''
        import tailnet_only
              reverse_proxy vps:3000
      '';
      virtualHosts."trilium.kalebdebre.de".extraConfig = ''
        import tailnet_only
              reverse_proxy vps:8394
      '';
      # virtualHosts."pihole.kalebdebre.de".extraConfig = ''
      #   reverse_proxy vps:2346
      # '';
      virtualHosts."copyparty.kalebdebre.de".extraConfig = ''
        import tailnet_only
              reverse_proxy  vps:3923
      '';
      # virtualHosts."plausible.kalebdebre.de".extraConfig = ''
      #   reverse_proxy localhost:8000
      # '';
      virtualHosts."gotify.kalebdebre.de".extraConfig = ''
        import tailnet_only
              reverse_proxy  vps:8001
      '';
      virtualHosts."pastebin.kalebdebre.de".extraConfig = ''
        import tailnet_only
              reverse_proxy  vps:8088
      '';
      virtualHosts."anki.kalebdebre.de".extraConfig = ''
        import tailnet_only
              reverse_proxy  vps:27701
      '';
      virtualHosts."vaultwarden.kalebdebre.de".extraConfig = ''
        import tailnet_only
              reverse_proxy  vps:8222{
              header_up X-Real-IP {remote_host}
              }
      '';
      virtualHosts."searx.kalebdebre.de".extraConfig = ''
        import tailnet_only
              reverse_proxy vps:8888
      '';
      virtualHosts."uptime-kuma.kalebdebre.de".extraConfig = ''
        import tailnet_only
              reverse_proxy  vps:3001
      '';
      virtualHosts."yamtrack.kalebdebre.de".extraConfig = ''
        import tailnet_only
              reverse_proxy htpc:8001
      '';
      virtualHosts."jellyfin.kalebdebre.de".extraConfig = ''
        import tailnet_only
              reverse_proxy htpc:8096
      '';
      virtualHosts."sonarr.kalebdebre.de".extraConfig = ''
        import tailnet_only
              reverse_proxy htpc:8989
      '';
      virtualHosts."radarr.kalebdebre.de".extraConfig = ''
        import tailnet_only
              reverse_proxy htpc:7878
      '';
      virtualHosts."bazarr.kalebdebre.de".extraConfig = ''
              reverse_proxy htpc:6767
        import tailnet_only
      '';
      virtualHosts."lidarr.kalebdebre.de".extraConfig = ''
        import tailnet_only
              reverse_proxy htpc:8686

      '';
      virtualHosts."readarr.kalebdebre.de".extraConfig = ''
        import tailnet_only
              reverse_proxy htpc:8787
      '';
      virtualHosts."prowlarr.kalebdebre.de".extraConfig = ''
        import tailnet_only
              reverse_proxy htpc:9696
      '';
      virtualHosts."jackett.kalebdebre.de".extraConfig = ''
        import tailnet_only
              reverse_proxy htpc:9117
      '';
      virtualHosts."seerr.kalebdebre.de".extraConfig = ''
        import tailnet_only
              reverse_proxy htpc:5055
      '';
      virtualHosts."sabnzbd.kalebdebre.de".extraConfig = ''
        import tailnet_only
              reverse_proxy htpc:8080
      '';
      virtualHosts."qbittorrent.kalebdebre.de".extraConfig = ''
        import tailnet_only
              reverse_proxy htpc:8088
      '';
      virtualHosts."audiobookshelf.kalebdebre.de".extraConfig = ''
        import tailnet_only
              reverse_proxy htpc:8000
      '';
      virtualHosts."immich.kalebdebre.de".extraConfig = ''
        import tailnet_only
              reverse_proxy htpc:2283
      '';
      virtualHosts."shoko.kalebdebre.de".extraConfig = ''
        import tailnet_only
              reverse_proxy htpc:8111
      '';
      virtualHosts."tuliprox.kalebdebre.de".extraConfig = ''
        import tailnet_only
              reverse_proxy htpc:8901
      '';
      virtualHosts."paperless.kalebdebre.de".extraConfig = ''
        import tailnet_only
              reverse_proxy htpc:28981
      '';
    };
  };
  # Tailscale UDP throughput optimizations for subnet router / exit node
  # Requires Tailscale >= 1.54 and Linux kernel >= 6.2
  # https://tailscale.com/kb/1320/performance-best-practices#linux-optimizations-for-subnet-routers-and-exit-nodes
  systemd.services.tailscale-ethtool-offload = {
    description =
      "Apply Tailscale UDP GRO offload settings for subnet router / exit node";
    after = [ "network-online.target" ];
    wants = [ "network-online.target" ];
    wantedBy = [ "multi-user.target" ];
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
      ExecStart =
        "${pkgs.ethtool}/bin/ethtool --features eth0 rx-udp-gro-forwarding on rx-gro-list off";
    };
  };

  networking = {
    hostName = "vps";
    firewall.allowedTCPPorts = [
      80
      443
      # 2346 # pihole
    ];

    nameservers = [ "9.9.9.9" "149.112.112.112" ];
    interfaces.eth0 = {
      ipv4.addresses = [{
        address = "82.39.212.95";
        prefixLength = 24;
      }];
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
            type =
              "EF02"; # BIOS boot partition — critical for GRUB legacy embedding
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
                  mountOptions = [ "compress=zstd" "noatime" ];
                  mountpoint = "/nix";
                };
                "/swap" = {
                  mountpoint = "/.swapvol";
                  mountOptions = [ "noatime" ];
                  swap = { swapfile.size = "1G"; };
                };
              };
            };
          };
        };
      };
    };
  };
  #disk-config.nix
  # disko.devices = {
  #   disk.disk1 = {
  #     device = lib.mkDefault "/dev/vda";
  #     type = "disk";
  #     content = {
  #       type = "gpt";
  #       partitions = {
  #         boot = {
  #           name = "boot";
  #           size = "1M";
  #           type = "EF02";
  #         };
  #         esp = {
  #           name = "ESP";
  #           size = "500M";
  #           type = "EF00";
  #           content = {
  #             type = "filesystem";
  #             format = "vfat";
  #             mountpoint = "/boot";
  #           };
  #         };
  #         root = {
  #           name = "root";
  #           size = "100%";
  #           content = {
  #             type = "btrfs";
  #             subvolumes = {
  #               "/root" = {
  #                 mountpoint = "/";
  #                 mountOptions = [ "subvol=root" ];
  #               };
  #             };
  #           };
  #         };
  #       };
  #     };
  #   };
  #   # lvm_vg = {
  #   #   pool = {
  #   #     type = "lvm_vg";
  #   #     lvs = {
  #   #       root = {
  #   #         size = "100%FREE";
  #   #         content = {
  #   #           type = "filesystem";
  #   #           format = "ext4";
  #   #           mountpoint = "/";
  #   #           mountOptions = [ "defaults" ];
  #   #         };
  #   #       };
  #   #     };
  #   #   };
  #   # };
  # };
  # swapDevices = [{
  #   device = "/var/lib/swapfile";
  #   size = 2 * 1024;
  # }];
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
