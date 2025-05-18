# pkgs/default.nix
{
  pkgs,
  nvf,
  ...
}:
{
  comic-code = pkgs.callPackage ./comic-code {};
  neovim = pkgs.callPackage ./neovim { inherit nvf; };
  scripts = (import ./scripts) { inherit pkgs; };
}
