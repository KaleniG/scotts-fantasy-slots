{
  description = "Scott's Fantasy Slots, an iPhone game, on a PC with keyboard, mouse or gamepad";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

  outputs = { self, nixpkgs }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
    in
    {
      packages.${system} = rec {
        scotts-fantasy-slots = pkgs.callPackage ./package.nix { };
        default = scotts-fantasy-slots;
      };

      overlays.default = final: _prev: {
        scotts-fantasy-slots = final.callPackage ./package.nix { };
      };

      # programs.scotts-fantasy-slots.enable = true;
      nixosModules.default = import ./nix/module.nix [ "environment" "systemPackages" ];
      homeManagerModules.default = import ./nix/module.nix [ "home" "packages" ];

      checks.${system} = {
        build = self.packages.${system}.default;
        shellcheck = pkgs.runCommand "shellcheck" { } ''
          ${pkgs.shellcheck}/bin/shellcheck ${./scotts-fantasy-slots} ${./make-zip} ${./android/build.sh}
          touch $out
        '';
      };
    };
}
