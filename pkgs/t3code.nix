{ inputs, ... }: {
  perSystem = { pkgs, self', ... }: let
    version = "0.1.16";

    # Upstream pins pnpm@12.26.0; the lockfile is rejected by nixpkgs' older pnpm_12.
    pnpm_12 = (pkgs.pnpm_12.override {
      version = "12.26.0";
      srcHash = "sha256-2tfLwn9otsByuIEozksOVV9f7jcPhIkVveMd6CfkQdc=";
      cargoHash = "sha256-VIwECY9es+86zTHN6nI+E8AakBn+1aB1+U0jbcV2H88=";
      cargoPatches = [ ];
    }).overrideAttrs (prev: {
      patches = [ ];
      cargoPatches = [ ];
      buildInputs = (prev.buildInputs or [ ]) ++ [ pkgs.zstd ];
    });

    unwrapped = (pkgs.t3code.unwrapped.override { inherit pnpm_12; }).overrideAttrs (finalAttrs: prev: {
      inherit version;

      src = inputs.t3code;

      postPatch = ''
        mkdir -p .generated/third-party-licenses/spdx/v3.28.0
        cp ${pkgs.spdx-license-list-data.json}/json/details/*.json \
          .generated/third-party-licenses/spdx/v3.28.0
      '';

      pnpmDeps = prev.pnpmDeps.overrideAttrs {
        inherit (finalAttrs) src version;
        outputHash = "sha256-knQiHSpNtu9qI3Ac52SGrejLsU7AXlQuZpyKH/a18Yg=";
      };
    });
  in {
    packages.t3code = pkgs.t3code.override {
      inherit (self'.packages) codex claude-code;

      t3code-resource-monitor = pkgs.t3code.resourceMonitor.overrideAttrs {
        inherit (unwrapped) src version;
        cargoDeps = pkgs.rustPlatform.fetchCargoVendor {
          inherit (unwrapped) src;
          sourceRoot = "source/native/resource-monitor";
          hash = "sha256-QartZALjE2BxgfKcV3CJjtG6oSNE/Vcbz2ESx1UrRbk=";
        };
      };
      t3code-unwrapped = unwrapped;
    };
  };
}
