{
  description = "My private collection of packages and modules";

  inputs = {
    nixpkgs = {
      url = "github:nixos/nixpkgs?ref=nixos-unstable";
    };

    nvf = {
      url = "github:notashelf/nvf";

      inputs = {
        nixpkgs = {
          follows = "nixpkgs";
        };
      };
    };
  };

  outputs = {
    self,
    nixpkgs,
    nvf,
    ...
  }:

  let
    forAllSystems = nixpkgs.lib.genAttrs nixpkgs.lib.systems.flakeExposed;

    pkgsFor = system:
      let pkgs = import nixpkgs { inherit system; };
        in (import ./pkgs) { inherit pkgs nvf; };

  in

  {
    packages = forAllSystems pkgsFor;

    overlays.default = (final: prev:
      self.packages.${prev.system}
    );


    # nixosModules = { ... };

    # homeManagerModules = { ... };
  };
}
