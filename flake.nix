{
  description = "Francesco's NixOS configuration";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.05";

    flake-utils.url = "github:numtide/flake-utils";

    home-manager = {
      url = "github:nix-community/home-manager/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nur = {
      url = "github:nix-community/NUR";
    };

    madness = {
      url = "github:antithesishq/madness";
    };

    agenix = {
      url = "github:ryantm/agenix";
    };

    oxalica = {
      url = "github:oxalica/rust-overlay";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    ghostty = {
      url = "github:ghostty-org/ghostty";
    };

    hex = {
      url = "github:anomalyco/hex";
    };

    llm-agents = {
      url = "github:numtide/llm-agents.nix";
    };

    rex = {
      url = "https://pkgs.superlogical.com/rex/nix/snapshot.tar.gz";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    secretspec = {
      url = "github:cachix/secretspec/v0.21.1";
      flake = false;
    };
  };

  outputs =
    { self, ... }@inputs:
      with inputs;
      {

        # expose overlay to output.
        overlays.default = (import ./overlays inputs);

        # common templates I use.
        templates = {
          rust = {
            path = ./templates/rust;
            description = "A rust project";
          };

          node = {
            path = ./templates/node;
            description = "A node project";
          };
        };

        # expose all modules in ./modules.
        nixosModules = builtins.listToAttrs (
          map
            (x: {
              name = x;
              value = import (./modules + "/${x}");
            })
            (builtins.attrNames (builtins.readDir ./modules))
        );

        # each directory in ./machines is a host.
        nixosConfigurations = builtins.listToAttrs (
          map
            (x: {
              name = x;
              value = nixpkgs.lib.nixosSystem {
                # Make inputs and the flake itself accessible as module parameters.
                # Technically, adding the inputs is redundant as they can be also
                # accessed with flake-self.inputs.X, but adding them individually
                # allows to only pass what is needed to each module.
                specialArgs = {
                  flake-self = self;
                }
                // inputs;
                system = "x86_64-linux";
                modules = [
                  (./machines + "/${x}/configuration.nix")
                  { imports = builtins.attrValues self.nixosModules; }
                  home-manager.nixosModules.home-manager
                  madness.nixosModules.madness
                  agenix.nixosModules.default
                ];
              };
            })
            (builtins.attrNames (builtins.readDir ./machines))
        );

        # home manager configuration.
        homeConfigurations = {
          minimal =
            { pkgs
            , lib
            , username
            , ...
            }:
            {
              imports = [
                ./home-manager/profiles/common.nix
              ]
              ++ (builtins.attrValues self.homeManagerModules);
            };

          desktop =
            { pkgs
            , lib
            , username
            , ...
            }:
            {
              imports = [
                ./home-manager/profiles/common.nix
                ./home-manager/profiles/desktop.nix
              ]
              ++ (builtins.attrValues self.homeManagerModules);
            };
        };

        # home manager modules.
        homeManagerModules = builtins.listToAttrs (
          map
            (x: {
              name = x;
              value = import (./home-manager/modules + "/${x}");
            })
            (builtins.attrNames (builtins.readDir ./home-manager/modules))
        );

      }
      //

      (flake-utils.lib.eachSystem [ "x86_64-linux" ]) (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system}.extend self.overlays.default;
        in
        {
          # Custom packages added via the overlay are selectively exposed here, to
          # allow using them from other flakes that import this one.
          packages = flake-utils.lib.flattenTree {
            hello-custom = pkgs.hello-custom;
            # devtools
            zed-editor-bin = pkgs.zed-editor-bin;
            secretspec = pkgs.secretspec;
            apalache = pkgs.apalache;
            specular = pkgs.specular;
            quint = pkgs.quint;
            gitbutler-cli = pkgs.gitbutler-cli;
            motherduck-cli = pkgs.motherduck-cli;
            aptakube = pkgs.aptakube;
            ghostty = pkgs.ghostty;
            amp-cli = pkgs.amp-cli;
            # fonts
            berkeley-mono = pkgs.berkeley-mono;
            # office
            mailspring = pkgs.mailspring;
            smile = pkgs.smile;
            tldraw = pkgs.tldraw;
            rex-rune-bin = pkgs.rex-rune-bin;
            leaf-bin = pkgs.leaf-bin;
            little-arms = pkgs.little-arms;
            kaya-go = pkgs.kaya-go;
            katrain = pkgs.katrain;
            darktable = pkgs.darktable;
          };
        }
      )
      //

      (flake-utils.lib.eachDefaultSystem (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system}.extend self.overlays.default;
        in
        {
          # format with `nix fmt`.
          formatter = nixpkgs.legacyPackages.${system}.nixpkgs-fmt;

          devShells = {
            ld = import ./shells/ld.nix { inherit pkgs; };
            node = import ./shells/node.nix { inherit pkgs; };
            go = import ./shells/go.nix { inherit pkgs; };
            protobuf = import ./shells/protobuf.nix { inherit pkgs; };
            rust = import ./shells/rust.nix { inherit pkgs; };
            azure = import ./shells/azure.nix { inherit pkgs; };
          };
        }
      ));
}
