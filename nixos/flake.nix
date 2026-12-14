{
  description = "NixAnime NixOS Configuration";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";

    # Optional: Antigravity IDE flake
    antigravity.url = "github:jacopone/antigravity-nix";
  };

  outputs = { self, nixpkgs, antigravity, ... }:
  let
    system = "x86_64-linux";
  in {
    nixosConfigurations.nixos = nixpkgs.lib.nixosSystem {
      inherit system;

      modules = [
        ./configuration.nix
        ./modules/rice-packages.nix

        {
          environment.systemPackages = [
            antigravity.packages.${system}.default
          ];
        }
      ];
    };
  };
}
