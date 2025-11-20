# pkgs/default.nix
{
  pkgs,
  nvf,
  ...
}:
{
  comic-code = pkgs.callPackage ./comic-code {};
  antigravity = pkgs.callPackage ./antigravity {};
  neovim = pkgs.callPackage ./neovim { inherit nvf; };
  scripts = (import ./scripts) { inherit pkgs; };
}
