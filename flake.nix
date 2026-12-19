{
  description = "Sharparam's games site";

  inputs = {
    nixpkgs.url = "https://channels.nixos.org/nixpkgs-unstable/nixexprs.tar.zst";
  };

  outputs =
    { self, nixpkgs, ... }:
    let
      inherit (nixpkgs) lib;
      systems = lib.systems.flakeExposed;
      forAllSystems = func: lib.genAttrs systems (system: func nixpkgs.legacyPackages.${system});
    in
    {
      packages = forAllSystems (pkgs: {
        default = pkgs.stdenvNoCC.mkDerivation {
          pname = "sharparam-games-site";
          version = self.shortRev or self.dirtyShortRev or "unknown";

          src = ./public;

          dontConfigure = true;
          dontBuild = true;

          installPhase = ''
            runHook preInstall
            cp -r . $out
            runHook postInstall
          '';

          meta = {
            description = "Static files for games.sharparam.com";
            homepage = "https://games.sharparam.com";
            platforms = lib.platforms.all;
          };
        };
      });

      formatter = forAllSystems (pkgs: pkgs.nixfmt-tree);
    };
}
