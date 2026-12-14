{
  description = "Effect-native primitives for Cloudflare Workers and Durable Objects, published as the effect-cf and effect-webtransport packages.";


  inputs = {
    core.url = "github:systemfsoftware/systemfsoftware/28c192fc592cf72cc9d4297fcd5e6540a50d52f9";
    nixpkgs.follows = "core/nixpkgs";
    pnpm-release-management.url = "github:systemfsoftware/pnpm-release-management/ea9d020a3ffd18fa34b85e39c1655b0756109f2b";
  };

  outputs = { self, core, nixpkgs, pnpm-release-management, ... }:
    let
      lib = nixpkgs.lib;
      systems = [ "x86_64-linux" "aarch64-linux" ];
      forEachSystem = fn: lib.genAttrs systems (system: fn nixpkgs.legacyPackages.${system});
      dprintOf = pkgs: core.lib.mkDprint { inherit pkgs; config = ./dprint.json; };

      workspaceOf = pkgs:
        pnpm-release-management.lib.mkPnpmWorkspacePackages {
          inherit pkgs;
          src = self;
          pname = "effect-cf";
          pnpm = pkgs.pnpm_12;
        };
    in
    {
      packages = forEachSystem (pkgs: workspaceOf pkgs // {
        dprint = dprintOf pkgs;
        default = dprintOf pkgs;
      });

      checks = forEachSystem (pkgs: {
        consumer-store = pnpm-release-management.lib.mkPnpmConsumerStore {
          inherit pkgs;
          src = self;
          pname = "effect-cf";
          pnpm = pkgs.pnpm_12;
        };
      });

      devShells = forEachSystem (pkgs: {
        default = pkgs.mkShell {
          packages = [
            (dprintOf pkgs)
            pkgs.nodejs_26
            pkgs.pnpm_12
          ];
        };
      });
    };
}
