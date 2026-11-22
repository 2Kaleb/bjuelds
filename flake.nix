{
  description = "A simple NixOS flake";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # nixos-hardware.url = "github:NixOS/nixos-hardware/master";
    nixpkgs-unstable = {
      url = "github:NixOS/nixpkgs/nixos-unstable";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    copyparty.url = "github:9001/copyparty";
    nixpkgs-yamtrack = {
      url = "github:dav-wolff/nixpkgs/yamtrack";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixpkgs-zotero = {
      url = "github:NixOS/nixpkgs/7a0f122f5090cf4c2ade2a13a0e229d4e19ba71f";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    moonshine.url = "github:hgaiser/moonshine";
  };

  outputs =
    inputs@{
      self,
      nixpkgs,
      nixpkgs-unstable,
      home-manager,
      disko,
      copyparty,
      moonshine,
      nixpkgs-yamtrack,
      nixpkgs-zotero,
    }:
    let
      system = "aarch64-linux";
      pkgs = import nixpkgs {
        inherit system;
        # config = {
        #   problems.handlers = {
        #     zfs.broken = "warn"; # or "ignore"
        #   };
        # };
      };
      pkgs-unstable = import nixpkgs-unstable { inherit system; };
    in
    {
      homeConfigurations = {
        "kdebre" = home-manager.lib.homeManagerConfiguration {
          inherit pkgs;
          config.allowUnfree = true;
          extraSpecialArgs = {
            inherit pkgs-unstable;
            overlays = [
              (final: prev: {
                zotero =
                  (import nixpkgs-zotero {
                    inherit system;
                    config.allowUnfree = true;
                  }).zotero;
              })
            ];
          };
          modules = [ ./items/google-trogdor.nix ];
        };
      };
      nixosConfigurations = {

        bjueld-da = nixpkgs.lib.nixosSystem rec {
          system = "x86_64-linux";
          specialArgs = {
            inherit moonshine;
            pkgs-unstable = import nixpkgs-unstable {
              config.allowUnfree = true;
              inherit system;
            };
          };
          modules = [
            ./bjuelds/bjueld-da.nix
            home-manager.nixosModules.home-manager
            {
              home-manager = {
                useGlobalPkgs = true;
                useUserPackages = true;
                users.kdebre = import ./items/bjueld-da.nix;
                extraSpecialArgs = {
                  pkgs-unstable = import nixpkgs-unstable {
                    config.allowUnfree = true;
                    inherit system;
                    overlays = [
                      (final: prev: {
                        zotero =
                          (import nixpkgs-zotero {
                            inherit system;
                            config.allowUnfree = true;
                          }).zotero;
                      })
                    ];
                  };
                };
              };
            }
          ];
        };

        bjueld-of = nixpkgs.lib.nixosSystem rec {
          system = "x86_64-linux";
          # specialArgs = {
          #   pkgs-unstable = import nixpkgs-unstable {
          #     config.allowUnfree = true;
          #     inherit system;
          #   };
          # };
          modules = [
            ./bjuelds/bjueld-of.nix
            home-manager.nixosModules.home-manager
            {
              home-manager = {
                useGlobalPkgs = true;
                useUserPackages = true;
                users.kdebre = import ./items/bjueld-da.nix;
                extraSpecialArgs = {
                  pkgs-unstable = import nixpkgs-unstable {
                    config.allowUnfree = true;
                    inherit system;
                    overlays = [
                      (final: prev: {
                        zotero =
                          (import nixpkgs-zotero {
                            inherit system;
                          }).zotero;
                      })
                    ];
                  };
                };
              };
            }
          ];
        };

        workstation = nixpkgs.lib.nixosSystem rec {
          system = "x86_64-linux";
          modules = [
            ./bjuelds/workstation.nix
            home-manager.nixosModules.home-manager
            {
              home-manager = {
                useGlobalPkgs = true;
                useUserPackages = true;
                extraSpecialArgs = {
                  pkgs-unstable = import nixpkgs-unstable {
                    config.allowUnfree = true;
                    inherit system;
                    overlays = [
                      (final: prev: {
                        zotero =
                          (import nixpkgs-zotero {
                            inherit system;
                          }).zotero;
                      })
                    ];
                  };
                };
                users.kdebre = import ./items/workstation.nix;
              };
            }
          ];
        };

        vps = nixpkgs.lib.nixosSystem rec {
          system = "x86_64-linux";
          specialArgs = {
            pkgs-unstable = import nixpkgs-unstable {
              # package set (nix attrset), not a path
              config.allowUnfree = true;
              inherit system;
            };
          };
          modules = [
            ./bjuelds/vps.nix
            disko.nixosModules.disko
            home-manager.nixosModules.home-manager
            copyparty.nixosModules.default
            {
              nixpkgs.overlays = [ copyparty.overlays.default ];
              home-manager = {
                useGlobalPkgs = true;
                useUserPackages = true;
                users.kdebre = import ./items/common-cli.nix;
                extraSpecialArgs = {
                  pkgs-unstable = import nixpkgs-unstable {
                    config.allowUnfree = true;
                    inherit system;
                  };
                };
              };
            }
          ];
        };

        htpc = nixpkgs.lib.nixosSystem rec {
          system = "x86_64-linux";
          specialArgs = {
            pkgs-unstable = import nixpkgs-unstable {
              config.allowUnfree = true;
              inherit system;
            };
            pkgs-yamtrack = import nixpkgs-yamtrack {
              inherit system;
            };
          };
          modules = [
            ./bjuelds/htpc.nix
            home-manager.nixosModules.home-manager
            "${nixpkgs-yamtrack}/nixos/modules/services/web-apps/yamtrack.nix" # adjust actual path
            {
              home-manager = {
                useGlobalPkgs = true;
                useUserPackages = true;
                users.kdebre = import ./items/common-cli.nix;
                extraSpecialArgs = {
                  pkgs-unstable = import nixpkgs-unstable {
                    config.allowUnfree = true;
                    inherit system;
                  };
                };
              };
            }
          ];
        };

        # nix build .#nixosConfigurations.exampleIso.config.system.build.isoImage
        custom-iso = nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          modules = [
            ./bjuelds/custom-iso.nix
            home-manager.nixosModules.home-manager
            {
              home-manager = {
                useGlobalPkgs = true;
                useUserPackages = true;
                users.kdebre = import ./items/custom-iso.nix;
                extraSpecialArgs = {
                  pkgs-unstable = import nixpkgs-unstable {
                    config.allowUnfree = true;
                    inherit system;
                  };
                };
              };
            }
          ];
        };
      };
    };
}
