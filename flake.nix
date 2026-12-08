{
  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";

    catppuccin = {
      url = "github:catppuccin/nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    darwin = {
      url = "github:lnl7/nix-darwin/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    agenix = {
      url = "github:ryantm/agenix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nixvim = {
      url = "github:nix-community/nixvim";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };
  outputs = {
    self,
    nixpkgs,
    darwin,
    home-manager,
    ...
  } @ inputs:
    {
      darwinConfigurations = {
        "heater" = darwin.lib.darwinSystem {
          system = "aarch64-darwin";
          modules = [
            self.darwinModules.default
            self.darwinModules.work
            home-manager.darwinModules.home-manager
          ];
          specialArgs = {inherit inputs;};
        };
        "kettle" = darwin.lib.darwinSystem {
          system = "aarch64-darwin";
          modules = [
            self.darwinModules.default
            self.darwinModules.linux-builder
            {
              # 16g host; vz caps the vm at the host's ram
              nix.linux-builder.config.virtualisation.darwin-builder.memorySize = 6 * 1024;
              home-manager.users.marco.programs.git.signing.signByDefault = false;
            }
            home-manager.darwinModules.home-manager
          ];
          specialArgs = {inherit inputs;};
        };
        "lamp" = darwin.lib.darwinSystem {
          system = "aarch64-darwin";
          modules = [
            self.darwinModules.default
            self.darwinModules.work
            self.darwinModules.workstation
            self.darwinModules.linux-builder
            home-manager.darwinModules.home-manager
          ];
          specialArgs = {inherit inputs;};
        };
      };

      nixosConfigurations = let
        mkHost = system: modules:
          nixpkgs.lib.nixosSystem {
            inherit system modules;
            specialArgs = {inherit inputs;};
          };
      in {
        blender = mkHost "x86_64-linux" [
          ./hosts/blender/configuration.nix
          self.nixosModules.default
        ];
        qraspi = mkHost "aarch64-linux" [
          ./hosts/qraspi/configuration.nix
          ./modules/nixos/adguard-home.nix
          self.nixosModules.minimal
        ];
        wraspi = mkHost "aarch64-linux" [
          ./hosts/wraspi/configuration.nix
          ./modules/nixos/adguard-home.nix
          self.nixosModules.minimal
        ];
        mixer = mkHost "x86_64-linux" [
          ./hosts/mixer/configuration.nix
          self.nixosModules.minimal
        ];
        k8s-lab = mkHost "x86_64-linux" [
          ./hosts/k8s-lab/configuration.nix
          self.nixosModules.minimal
        ];
        github-runner = mkHost "x86_64-linux" [
          ./hosts/github-runner/configuration.nix
          self.nixosModules.minimal
        ];
        fridge = mkHost "x86_64-linux" [
          ./hosts/fridge/configuration.nix
          self.nixosModules.minimal
        ];
        db-1 = mkHost "x86_64-linux" [
          ./hosts/db-1/configuration.nix
          self.nixosModules.minimal
        ];
        wooper = mkHost "aarch64-linux" [
          ./hosts/wooper/configuration.nix
          self.nixosModules.default
        ];
        swayvm = mkHost "aarch64-linux" [
          ./hosts/swayvm/configuration.nix
          ./modules/nixos/home-manager.nix
          self.nixosModules.minimal
        ];
        headlessvm = mkHost "aarch64-linux" [
          ./hosts/headlessvm/configuration.nix
          ./modules/nixos/home-manager.nix
          self.nixosModules.minimal
        ];

        live = nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          modules = [
            "${nixpkgs}/nixos/modules/installer/cd-dvd/installation-cd-minimal.nix"
            {
              users.users.root.openssh.authorizedKeys.keys = self.users.marco.ssh.publicKeys;
            }
          ];
        };
      };

      nixosModules = {
        default = ./modules/nixos/base/default.nix;
        minimal = ./modules/nixos/base/minimal.nix;
        sdImage = {lib, ...}: {
          imports = ["${nixpkgs}/nixos/modules/installer/sd-card/sd-image-aarch64.nix"];
          boot.supportedFilesystems.zfs = lib.mkForce false;
        };
      };

      darwinModules = {
        default = ./modules/darwin/base/default.nix;
        work = ./modules/darwin/work/default.nix;
        workstation = ./modules/darwin/workstation/default.nix;
        linux-builder = ./modules/darwin/linux-builder.nix;
      };

      homeConfigurations = let
        codebergMirrors = _final: prev: {
          vimPlugins =
            prev.vimPlugins
            // nixpkgs.lib.genAttrs ["nvim-lint" "nvim-dap" "nvim-dap-python"] (name:
              prev.vimPlugins.${name}.overrideAttrs (old: {
                src = old.src.overrideAttrs (_: {
                  url = "https://github.com/mfussenegger/${name}";
                });
              }));
        };
      in
        nixpkgs.lib.genAttrs ["x86_64-linux" "aarch64-linux"] (system: {
          default = home-manager.lib.homeManagerConfiguration {
            pkgs = import nixpkgs {
              inherit system;
              config.allowUnfree = true;
              overlays = [codebergMirrors];
            };
            extraSpecialArgs = {inherit inputs;};
            modules = [
              ./modules/home-manager/base/default.nix
              ({pkgs, ...}: {
                home.username = "dev";
                home.homeDirectory = "/home/dev";
                nix.package = pkgs.nix;
                nix.settings.sandbox = false;
                programs.bash.enable = true;
              })
            ];
          };
        });

      images = {
        qraspi =
          (self.nixosConfigurations.qraspi.extendModules {
            modules = [self.nixosModules.sdImage];
          }).config.system.build.sdImage;

        wraspi =
          (self.nixosConfigurations.wraspi.extendModules {
            modules = [self.nixosModules.sdImage];
          }).config.system.build.sdImage;

        live = self.nixosConfigurations.live.config.system.build.isoImage;
      };

      users = import ./users.nix;
    }
    // (
      let
        systems = [
          "x86_64-linux"
          "aarch64-linux"
          "x86_64-darwin"
          "aarch64-darwin"
        ];
      in {
        formatter = nixpkgs.lib.genAttrs systems (
          system:
            nixpkgs.legacyPackages.${system}.alejandra
        );

        packages = nixpkgs.lib.genAttrs systems (system:
          {
            docs = import ./lib/docs {
              pkgs = nixpkgs.legacyPackages.${system};
              inherit (nixpkgs) lib;
              inherit inputs;
            };
          }
          // nixpkgs.lib.optionalAttrs (system == "aarch64-darwin") {
            swayvm = self.nixosConfigurations.swayvm.config.system.build.vm;
            headlessvm = self.nixosConfigurations.headlessvm.config.system.build.vm;
          });

        apps = nixpkgs.lib.genAttrs systems (system: let
          pkgs = nixpkgs.legacyPackages.${system};
          # nixvim build from an existing home-manager eval (vim.nix is in base,
          # so any host gives the same config).
          nixvimBuild =
            {
              aarch64-darwin = self.darwinConfigurations.lamp.config.home-manager.users.marco.programs.nixvim.build;
              aarch64-linux = self.homeConfigurations.aarch64-linux.default.config.programs.nixvim.build;
              x86_64-linux = self.homeConfigurations.x86_64-linux.default.config.programs.nixvim.build;
            }
            .${
              system
            }
            or null;
        in
          nixpkgs.lib.optionalAttrs (nixvimBuild != null) {
            vim = {
              type = "app";
              meta.description = "Preview the repo's nixvim config without switching";
              # The installed wrapper reads ~/.config/nvim/init.lua; point it at
              # the freshly built init instead. Plugins come from the wrapper.
              program = nixpkgs.lib.getExe (pkgs.writeShellScriptBin "vim-preview" ''
                exec ${nixvimBuild.package}/bin/nvim -u ${nixvimBuild.initFile} "$@"
              '');
            };
          }
          // {
            docs = {
              type = "app";
              meta.description = "Regenerate docs/ from the flake";
              program = nixpkgs.lib.getExe (pkgs.writeShellApplication {
                name = "docs";
                runtimeInputs = [pkgs.git];
                text = ''
                  root=$(git rev-parse --show-toplevel 2>/dev/null || pwd)
                  mkdir -p "$root/docs"
                  for f in ${self.packages.${system}.docs}/*; do
                    install -m 644 "$f" "$root/docs/$(basename "$f")"
                    echo "wrote docs/$(basename "$f")"
                  done
                '';
              });
            };
          });
      }
    );
}
