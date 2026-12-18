{ pkgs, ... }:

{
  imports = [
    ./common-cli.nix
    ./common-gui.nix
  ];

  services = {
    printing = {
      enable = true; # dnssd://EPSON%20ET-2820%20Series._ipp._tcp.local/?uuid=cfe92100-67c4-11d4-a45f-a4d73c2ed8fe
    };
  };

  networking.hostName = "workstation";

  # Generates /etc/fstab
  fileSystems = {
    "/" = {
      device = "/dev/sda5";
      fsType = "ext4";
    };
    "/boot" = {
      device = "/dev/sda1";
      fsType = "vfat";
      options = [
        "fmask=0077"
        "dmask=0077"
      ];
    };
    "/home/kdebre/mnt/NTFS" = {
      device = "/dev/sda6";
      fsType = "ntfs3";
      options = [
        "uid=1000"
        "gid=100"
        "noauto"
      ];
    };
    "/home/kdebre/mnt/nethome" = {
      device = "//venediger.nt.e-technik.tu-darmstadt.de/kd7bi";
      fsType = "cifs";
      options = [
        "uid=1000"
        "gid=100"
        "credentials=/home/kdebre/.secrets-nethome"
      ];
    };
    "/home/kdebre/mnt/qnap" = {
      device = "//st01.must.e-technik.tu-darmstadt.de/nts-group";
      fsType = "cifs";
      options = [
        "uid=1000"
        "gid=100"
        "credentials=/home/kdebre/.secrets-qnap"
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
    "/home/kdebre/mnt/hessenbox" = {
      device = "https://next.hessenbox.de/remote.php/dav/files/kt91koru%40tu-darmstadt.de";
      fsType = "davfs";
      options = [
        "user"
        "noauto"
      ];
    };
  };

  swapDevices = [
    {
      device = "/var/lib/swapfile";
      size = 8 * 1024;
    }
  ];

  boot = {
    supportedFilesystems = [ "ntfs" ];
  };

  system.stateVersion = "24.11";

}
