{
  description = "Anas' packages and modules";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    flake-parts.url = "github:hercules-ci/flake-parts";
    import-tree.url = "github:vic/import-tree";

    nvf = {
      url = "github:notashelf/nvf";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    wrappers = {
      url = "github:BirdeeHub/nix-wrapper-modules";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Project sources. Their own flakes and lock files are not evaluated.
    # Licensed sources stay in separate private repositories.
    comic-code = {
      url = "git+ssh://git@github.com/anoosa1/comic-code.git";
      flake = false;
    };

    font-awesome-pro = {
      url = "git+ssh://git@github.com/anoosa1/font-awesome-pro.git";
      flake = false;
    };

    stardew-valley = {
      url = "git+ssh://git@github.com/anoosa1/stardew-valley.git?lfs=1";
      flake = false;
    };

    awm = {
      url = "git+file:///home/anas/.t3/projects/awm";
      flake = false;
    };

    atk = {
      url = "git+file:///home/anas/.t3/projects/atk";
      flake = false;
    };

    ashell = {
      url = "git+file:///home/anas/.t3/projects/ashell";
      flake = false;
    };

    scripts = {
      url = "github:anoosa1/scripts";
      flake = false;
    };

    discordo = {
      url = "github:ayn2op/discordo";
      flake = false;
    };

    fourget = {
      url = "https://git.4rpa.net/lolcat/4get/archive/master.tar.gz";
      flake = false;
    };

    t3code = {
      url = "github:pingdotgg/t3code/v0.1.16";
      flake = false;
    };

    wptui = {
      url = "github:Andiveli/wptui/v0.4.0";
      flake = false;
    };

    zigpeek = {
      url = "github:TanGentleman/zigpeek";
      flake = false;
    };
  };

  outputs = inputs: inputs.flake-parts.lib.mkFlake { inherit inputs; } {
    imports = [
      inputs.wrappers.flakeModules.wrappers
      (inputs.import-tree ./pkgs)
    ];

    systems = [ "x86_64-linux" "aarch64-linux" ];

    perSystem = { system, ... }: {
      _module.args.pkgs = import inputs.nixpkgs {
        inherit system;
        config.allowUnfree = true;
      };
    };

    flake.overlays.default = _final: prev: {
      apkgs = inputs.self.packages.${prev.stdenv.hostPlatform.system};
    };
  };
}
