# pkgs/default.nix
{
  pkgs,
  nvf,
  ...
}:
{
  bat = pkgs.callPackage ./bat { bat = pkgs.bat; };
  kitty = pkgs.callPackage ./kitty { kitty = pkgs.kitty; };
  comic-code = pkgs.callPackage ./comic-code {};
  font-awesome-pro = pkgs.callPackage ./font-awesome-pro {};
  neovim = pkgs.callPackage ./neovim { inherit nvf; };

  se = pkgs.callPackage ./se.nix {};
  dmenupower = pkgs.callPackage ./dmenupower.nix {};
  dmenuunicode = pkgs.callPackage ./dmenuunicode.nix {};
  dmenuscreenshot = pkgs.callPackage ./dmenuscreenshot.nix {};
  qndl = pkgs.callPackage ./qndl.nix {};
  linkhandler = pkgs.callPackage ./linkhandler.nix {
    inherit pkgs;
    qndl = pkgs.qndl;
  };
  dmenuhandler = pkgs.callPackage ./dmenuhandler.nix {
    inherit pkgs;
    qndl = pkgs.qndl;
  };
}
