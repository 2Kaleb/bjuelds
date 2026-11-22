{ pkgs, lib, ... }:

{
  imports = [
    ./common-cli.nix
    ./common-gui.nix
    ./gaming.nix
  ];
  environment.systemPackages = with pkgs; [
    davinci-resolve
    llama-cpp-rocm
  ];
  services.home-assistant.enable = true;
  # services.udev.extraRules=  ''
  # SUBSYSTEM=="usb", ATTRS{idVendor}=="057e", ATTRS{idProduct}=="3000", GROUP="plugdev", MODE="0666"
  # '';
  # users.groups.plugdev=[];
  hardware.bluetooth.enable = true;
  environment.variables = {
    RUSTICL_ENABLE = "radeonsi"; # # Enables Rusticl (OpenCL) support for davinci-resolve
  };

  hardware = {
    amdgpu.opencl.enable = true; # adds    pkgs.rocmPackages.clr pkgs.rocmPackages.clr.icd
    graphics = {
      extraPackages = with pkgs; [
        mesa.opencl # Enables Rusticl (OpenCL) support
      ];
    };
    sane = {
      enable = true;
      extraBackends = with pkgs; [ epkowa ];
    };
  };
  networking = {
    hostName = "bjueld-da";
  };
  networking.interfaces."enp8s0".wakeOnLan.enable = true;
  programs.virt-manager.enable = true;
  virtualisation.libvirtd = {
    enable = true;
    qemu.package = pkgs.qemu_kvm;
  };
  users.users.kdebre.extraGroups = [
    "plugdev"
    "libvirtd"
  ];

  fileSystems = {
    "/" = {
      device = "/dev/nvme0n1p5";
      fsType = "ext4";
    };
    "/boot" = {
      device = "/dev/nvme0n1p1";
      fsType = "vfat";
      options = [
        "fmask=0077"
        "dmask=0077"
      ];
    };
    "/home/kdebre/mnt/Games" = {
      device = "/dev/nvme0n1p6";
      fsType = "btrfs";
      options = [ "subvol=Games" ];
    };
    "/home/kdebre/mnt/Data" = {
      device = "/dev/nvme0n1p6";
      fsType = "btrfs";
      options = [
        "noauto"
        "subvol=Data"
      ];
    };
    "/home/kdebre/mnt/NTFS" = {
      device = "/dev/nvme0n1p7";
      fsType = "ntfs3";
      options = [ "noauto" ];
    };
    "/home/kdebre/mnt/copyparty" = {
      device = "http://vps:3923";
      fsType = "davfs";
      options = [
        "user"
        "noauto"
      ];
    };
    "/home/kdebre/mnt/nethome" = {
      device = "//venediger.nt.e-technik.tu-darmstadt.de/kd7bi";
      fsType = "cifs";
      options = [
        "noauto"
        "uid=1000"
        "gid=100"
        "credentials=/home/kdebre/.secrets-nethome"
      ];
    };
  };

  boot = {
    kernelModules = [ "kvm-amd" ];
    supportedFilesystems = [ "ntfs" ];
    loader.timeout = lib.mkForce null;
  };

  system.stateVersion = "24.05";

}
