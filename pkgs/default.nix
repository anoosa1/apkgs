# pkgs/default.nix
{
  pkgs,
  nvf,
  ...
}:
{
  comic-code = pkgs.callPackage ./comic-code {};
  dwl = pkgs.callPackage ./dwl {};
  neovim = pkgs.callPackage ./neovim { inherit nvf; };
}
