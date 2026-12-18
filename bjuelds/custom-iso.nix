{
  modulesPath,
  lib,
  pkgs,
  ...
}:
{

  imports = [
    "${modulesPath}/installer/cd-dvd/installation-cd-minimal.nix"
    ./common-cli.nix
    ./common-gui.nix
  ];
  networking.hostName = "der-geraet";
  users.users.kdebre = {
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIMR5MeTKnY2McxkQKmnLnVjAgkBFQC2XvOI+Sxb/UymV 2025"
    ];
  };

  services.getty.autologinUser = lib.mkForce "kdebre";
  boot = {
    # no bootloader, because this is a live system
    kernelPackages = lib.mkForce pkgs.linuxPackages;
    loader = {
      systemd-boot = {
        enable = lib.mkForce false;
        # edk2-uefi-shell.enable = true;
      };
      # efi.canTouchEfiVariables = true;
      timeout = lib.mkForce null;
    };
  };
}
