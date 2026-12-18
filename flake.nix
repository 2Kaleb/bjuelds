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
    copyparty = {
      url = "github:9001/copyparty";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixpkgs-yamtrack = {
      url = "github:dav-wolff/nixpkgs/yamtrack";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixpkgs-zotero = {
      url = "github:NixOS/nixpkgs/7a0f122f5090cf4c2ade2a13a0e229d4e19ba71f";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # moonshine = {
    #   url = "github:hgaiser/moonshine";
    #   inputs.nixpkgs.follows = "nixpkgs";
    # };
  };

  outputs =
    inputs@{
      self,
      nixpkgs,
      nixpkgs-unstable,
      home-manager,
      disko,
      copyparty,
      # moonshine,
      nixpkgs-yamtrack,
      nixpkgs-zotero,
    }:
    let
      mkPkgsUnstable =
        system:
        import nixpkgs-unstable {
          inherit system;
          config.allowUnfree = true;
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
      mkHost =
        {
          system ? "x86_64-linux",
          modules,
          hmUser,
          extraSpecialArgs ? { },
        }:
        let
          pkgs-unstable = mkPkgsUnstable system;
        in
        nixpkgs.lib.nixosSystem {
          inherit system;
          specialArgs = {
            inherit pkgs-unstable;
          }
          // extraSpecialArgs;
          modules = modules ++ [
            home-manager.nixosModules.home-manager
            {
              home-manager = {
                useGlobalPkgs = true;
                useUserPackages = true;
                users.kdebre = import hmUser;
                extraSpecialArgs = {
                  inherit pkgs-unstable;
                };
              };
            }
          ];
        };
    in
    {
      homeConfigurations."kdebre" = home-manager.lib.homeManagerConfiguration {
        pkgs = import nixpkgs {
          system = "aarch64-linux";
          config.allowUnfree = true;
        };
        extraSpecialArgs = {
          pkgs-unstable = mkPkgsUnstable "aarch64-linux";
        };
        modules = [ ./items/google-trogdor.nix ];
      };

      nixosConfigurations = {
        bjueld-da = mkHost {
          modules = [ ./bjuelds/bjueld-da.nix ];
          hmUser = ./items/bjueld-da.nix;
        };

        bjueld-of = mkHost {
          modules = [ ./bjuelds/bjueld-of.nix ];
          hmUser = ./items/bjueld-da.nix;
        };

        workstation = mkHost {
          modules = [ ./bjuelds/workstation.nix ];
          hmUser = ./items/workstation.nix;
        };

        vps = mkHost {
          modules = [
            ./bjuelds/vps.nix
            disko.nixosModules.disko
            copyparty.nixosModules.default
            { nixpkgs.overlays = [ copyparty.overlays.default ]; }
          ];
          hmUser = ./items/common-cli.nix;
        };

        htpc = mkHost {
          modules = [
            ./bjuelds/htpc.nix
            disko.nixosModules.disko
            "${nixpkgs-yamtrack}/nixos/modules/services/web-apps/yamtrack.nix"
          ];
          hmUser = ./items/common-cli.nix;
          extraSpecialArgs = {
            pkgs-yamtrack = import nixpkgs-yamtrack { system = "x86_64-linux"; };
          };
        };

        # nix build .#nixosConfigurations.custom-iso.config.system.build.isoImage
        custom-iso = mkHost {
          modules = [ ./bjuelds/custom-iso.nix ];
          hmUser = ./items/custom-iso.nix;
        };
      };
    };
  # let
  #   system = "aarch64-linux";
  #   pkgs-unstable = import nixpkgs-unstable {
  #     inherit system;
  #     config.allowUnfree = true;
  #     overlays = [
  #       (final: prev: {
  #         zotero =
  #           (import nixpkgs-zotero {
  #             inherit system;
  #             config.allowUnfree = true;
  #           }).zotero;
  #       })
  #     ];
  #   };
  # in
  # {
  #       homeConfigurations = {
  #         "kdebre" = home-manager.lib.homeManagerConfiguration {
  #           system = "aarch64-linux";
  #           pkgs = import nixpkgs {
  #             inherit system;
  #           };
  #           config.allowUnfree = true;
  #           extraSpecialArgs = {
  #             inherit pkgs-unstable;
  #           };
  #           modules = [ ./items/google-trogdor.nix ];
  #         };
  #       };
  #       nixosConfigurations = {
  #         bjueld-da = nixpkgs.lib.nixosSystem rec {
  #           system = "x86_64-linux";
  #           specialArgs = {
  #             # inherit moonshine;
  #             inherit pkgs-unstable;
  #           };
  #           modules = [
  #             ./bjuelds/bjueld-da.nix
  #             home-manager.nixosModules.home-manager
  #             {
  #               home-manager = {
  #                 useGlobalPkgs = true;
  #                 useUserPackages = true;
  #                 users.kdebre = import ./items/bjueld-da.nix;
  #                 extraSpecialArgs = {
  #                   pkgs-unstable = import nixpkgs-unstable {
  #                     config.allowUnfree = true;
  #                     inherit system;
  #                     overlays = [
  #                       (final: prev: {
  #                         zotero =
  #                           (import nixpkgs-zotero {
  #                             inherit system;
  #                             config.allowUnfree = true;
  #                           }).zotero;
  #                       })
  #                     ];
  #                   };
  #                 };
  #               };
  #             }
  #           ];
  #         };
  #
  #         bjueld-of = nixpkgs.lib.nixosSystem rec {
  #           system = "x86_64-linux";
  #           modules = [
  #             ./bjuelds/bjueld-of.nix
  #             home-manager.nixosModules.home-manager
  #             {
  #               home-manager = {
  #                 useGlobalPkgs = true;
  #                 useUserPackages = true;
  #                 users.kdebre = import ./items/bjueld-da.nix;
  #                 extraSpecialArgs = {
  #                   pkgs-unstable = import nixpkgs-unstable {
  #                     config.allowUnfree = true;
  #                     inherit system;
  #                     overlays = [
  #                       (final: prev: {
  #                         zotero =
  #                           (import nixpkgs-zotero {
  #                             inherit system;
  #                           }).zotero;
  #                       })
  #                     ];
  #                   };
  #                 };
  #               };
  #             }
  #           ];
  #         };
  #
  #         workstation = nixpkgs.lib.nixosSystem rec {
  #           system = "x86_64-linux";
  #           modules = [
  #             ./bjuelds/workstation.nix
  #             home-manager.nixosModules.home-manager
  #             {
  #               home-manager = {
  #                 useGlobalPkgs = true;
  #                 useUserPackages = true;
  #                 extraSpecialArgs = {
  #                   pkgs-unstable = import nixpkgs-unstable {
  #                     config.allowUnfree = true;
  #                     inherit system;
  #                     overlays = [
  #                       (final: prev: {
  #                         zotero =
  #                           (import nixpkgs-zotero {
  #                             inherit system;
  #                           }).zotero;
  #                       })
  #                     ];
  #                   };
  #                 };
  #                 users.kdebre = import ./items/workstation.nix;
  #               };
  #             }
  #           ];
  #         };
  #
  #         vps = nixpkgs.lib.nixosSystem rec {
  #           system = "x86_64-linux";
  #           specialArgs = {
  #             inherit pkgs-unstable;
  #           };
  #           modules = [
  #             ./bjuelds/vps.nix
  #             disko.nixosModules.disko
  #             home-manager.nixosModules.home-manager
  #             copyparty.nixosModules.default
  #             {
  #               nixpkgs.overlays = [ copyparty.overlays.default ];
  #               home-manager = {
  #                 useGlobalPkgs = true;
  #                 useUserPackages = true;
  #                 users.kdebre = import ./items/common-cli.nix;
  #                 extraSpecialArgs = {
  #                   pkgs-unstable = import nixpkgs-unstable {
  #                     config.allowUnfree = true;
  #                     inherit system;
  #                   };
  #                 };
  #               };
  #             }
  #           ];
  #         };
  #
  #         htpc = nixpkgs.lib.nixosSystem rec {
  #           system = "x86_64-linux";
  #           specialArgs = {
  #             # inherit pkgs-unstable;
  #             pkgs-unstable = import nixpkgs-unstable {
  #               config.allowUnfree = true;
  #               inherit system;
  #             };
  #             pkgs-yamtrack = import nixpkgs-yamtrack {
  #               inherit system;
  #             };
  #           };
  #           modules = [
  #             ./bjuelds/htpc.nix
  #             disko.nixosModules.disko
  #             home-manager.nixosModules.home-manager
  #             "${nixpkgs-yamtrack}/nixos/modules/services/web-apps/yamtrack.nix" # adjust actual path
  #             {
  #               home-manager = {
  #                 useGlobalPkgs = true;
  #                 useUserPackages = true;
  #                 users.kdebre = import ./items/common-cli.nix;
  #                 extraSpecialArgs = {
  #                   pkgs-unstable = import nixpkgs-unstable {
  #                     config.allowUnfree = true;
  #                     inherit system;
  #                   };
  #                 };
  #               };
  #             }
  #           ];
  #         };
  #
  #         # nix build .#nixosConfigurations.exampleIso.config.system.build.isoImage
  #         custom-iso = nixpkgs.lib.nixosSystem {
  #           system = "x86_64-linux";
  #           modules = [
  #             ./bjuelds/custom-iso.nix
  #             home-manager.nixosModules.home-manager
  #             {
  #               home-manager = {
  #                 useGlobalPkgs = true;
  #                 useUserPackages = true;
  #                 users.kdebre = import ./items/custom-iso.nix;
  #                 extraSpecialArgs = {
  #                   pkgs-unstable = import nixpkgs-unstable {
  #                     config.allowUnfree = true;
  #                     inherit system;
  #                   };
  #                 };
  #               };
  #             }
  #           ];
  #         };
  #       };
  #     };
}
