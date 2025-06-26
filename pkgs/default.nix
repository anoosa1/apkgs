# pkgs/default.nix
{
  pkgs,
  nvf,
  ...
}:
{
  comic-code = pkgs.callPackage ./comic-code {};
  font-awesome-pro = pkgs.callPackage ./font-awesome-pro {};
  neovim = pkgs.callPackage ./neovim { inherit nvf; };
  scripts = (import ./scripts) { inherit pkgs; };
}
