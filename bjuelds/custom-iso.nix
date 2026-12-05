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
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIH03/nW+q46o6KJub00y6Oyvu9mTAGJvQeczu/oRr5B+ u0_a256@localhost"
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIJaRoWDLUQ6metfeLj5xHk4Q24Em+/v6WoyKwqJKirVr u0_a118@localhost"
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIJ9Y7KCg1j193UzOQwX7d/vkF2pzKC2tbip2HEgyml++ kdebre@google-trogdor"
    ];
  };

  services.getty.autologinUser = lib.mkForce "kdebre";
  boot = {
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
