{
  description = "personal profile picture";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs?ref=nixos-unstable";
  };

  outputs = {
    self,
    nixpkgs,
  }: let
    allSystems = [
      "x86_64-linux"
      "aarch64-linux"
      "x86_64-darwin"
      "aarch64-darwin"
    ];
    forAllSystems = f:
      nixpkgs.lib.genAttrs allSystems (
        system:
          f {
            pkgs = import nixpkgs {inherit system;};
          }
      );
  in {
    packages = forAllSystems (
      {pkgs}: {
        default = pkgs.stdenvNoCC.mkDerivation {
          name = "profile";
          nativeBuildInputs = with pkgs; [
            resvg
            ultimate-oldschool-pc-font-pack
          ];
          src = ./.;

          buildPhase = ''
            runHook preBuild
            resvg --list-fonts \
              --skip-system-fonts \
              --font-family="Px437 IBM VGA 8x16" \
              --use-font-file=${pkgs.ultimate-oldschool-pc-font-pack}/share/fonts/truetype/Px437_IBM_VGA_8x16.ttf
            ${builtins.concatStringsSep "\n" (
              map
              (dim: ''
                resvg profile.svg profile-${dim}.png -w ${dim} -h ${dim} \
                  --skip-system-fonts \
                  --font-family="Px437 IBM VGA 8x16" \
                  --use-font-file=${pkgs.ultimate-oldschool-pc-font-pack}/share/fonts/truetype/Px437_IBM_VGA_8x16.ttf
              '')
              [
                "16"
                "64"
                "250"
                "512"
                "1024"
                "2048"
              ]
            )}
            runHook postBuild
          '';

          installPhase = ''
            runHook preInstall
            mkdir -p $out
            install -Dm655 *.png $out/
            runHook postInstall
          '';
        };
      }
    );
  };
}
