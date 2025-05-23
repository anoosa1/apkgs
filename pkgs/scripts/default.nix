# pkgs/scripts/default.nix
{
  pkgs
}:
let
  scripts = rec {
  
    se = pkgs.callPackage ./se.nix {};
    qndl = pkgs.callPackage ./qndl.nix {};
    dmenupower = pkgs.callPackage ./dmenupower.nix {};
    linkhandler = pkgs.callPackage ./linkhandler.nix {
      inherit pkgs;
      qndl = scripts.qndl;
    };
    dmenuhandler = pkgs.callPackage ./dmenuhandler.nix {
      inherit pkgs;
      qndl = scripts.qndl;
    };
  };
in
scripts
