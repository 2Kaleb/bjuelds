{ pkgs, ... }:

{
  imports = [
    ./common-cli.nix
    ./common-gui.nix
  ];

  networking.hostName = "bjueld-of";

  services.lact.enable = true;
  services = {
    avahi = {
      enable = true;
      nssmdns4 = true;
      openFirewall = true;
    };
    printing = {
      enable = true; # dnssd://EPSON%20ET-2820%20Series._ipp._tcp.local/?uuid=cfe92100-67c4-11d4-a45f-a4d73c2ed8fe
      drivers = with pkgs; [
        cups-filters
        cups-browsed
      ];
    };
  };
  # hardware.sane = {
  #   enable = true;
  #   extraBackends = with pkgs; [
  #     sane-airscan
  #     epkowa
  #   ];
  # };

  users.users."kdebre" = {
    extraGroups = [
      "scanner"
      "lp"
    ];
  };

  fileSystems = {
    "/boot" = {
      device = "/dev/nvme0n1p1";
      fsType = "vfat";
      options = [
        "fmask=0022"
        "dmask=0022"
      ];
    };
    "/" = {
      device = "/dev/nvme0n1p2";
      fsType = "btrfs";
      options = [
        "compress=zstd"
        "subvol=root"
      ];
    };

    "/home" = {
      device = "/dev/nvme0n1p2";
      fsType = "btrfs";
      options = [
        "compress=zstd"
        "subvol=home"
      ];
    };

    "/nix" = {
      device = "/dev/nvme0n1p2";
      fsType = "btrfs";
      options = [
        "compress=zstd"
        "subvol=nix"
        "noatime"
      ];
    };
    "/swap" = {
      device = "/dev/nvme0n1p2";
      fsType = "btrfs";
      options = [
        "noatime"
        "subvol=swap"
      ];
    };
    "/home/kdebre/mnt/copyparty" = {
      device = "http://vps:3923";
      fsType = "davfs";
      options = [
        "user"
        "noauto"
      ];
    };
  };

  swapDevices = [
    {
      device = "/swap/swapfile";
      size = 8 * 1024;
    }
  ];

  networking.firewall.allowedTCPPorts = [
    3240 # USBip
  ];

  boot = {
    # extraModulePackages = with pkgs.linuxPackages_latest; [ usbip ];
    kernelModules = [
      "vhci_hcd"
      "usbip_host"
    ];
    initrd.availableKernelModules = [
      "nvme"
      "ehci_pci"
      "xhci_pci"
      "usb_storage"
      "usbhid"
      "sd_mod"
    ];
  };
  system.stateVersion = "25.05";

}
