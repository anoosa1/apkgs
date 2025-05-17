# pkgs/default.nix
{
  pkgs,
  nvf,
  ...
}:
{
  comic-code = pkgs.callPackage ./comic-code {};
  anoosavim = pkgs.callPackage ./neovim { inherit nvf; };
}
