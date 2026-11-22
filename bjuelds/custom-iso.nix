{ modulesPath, lib, ... }:
{

  imports = [
    "${modulesPath}/installer/cd-dvd/installation-cd-minimal.nix"
    ./common-cli.nix
    ./common-gui.nix
  ];
  networking.hostName = "der-geraet";

  services.getty.autologinUser = lib.mkForce "nixos";
  boot = {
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
