# pkgs/scripts/default.nix
{
  pkgs
}:
let
  scripts = rec {
  
    se = pkgs.callPackage ./se.nix {};
    dmenupower = pkgs.callPackage ./dmenupower.nix {};
    dmenuunicode = pkgs.callPackage ./dmenuunicode.nix {};
    dmenuscreenshot = pkgs.callPackage ./dmenuscreenshot.nix {};
    qndl = pkgs.callPackage ./qndl.nix {};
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
