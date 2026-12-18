{ pkgs, ... }:

{
  imports = [
    ./common-cli.nix
    ./common-gui.nix
  ];
  home.packages = with pkgs; [
    baobab
    czkawka
    gparted
    # furmark
    # unigine-superposition
    # geekbench
    # kdiskmark
    # fio
    smartmontools
    mediawriter
    electrum
  ];
}
