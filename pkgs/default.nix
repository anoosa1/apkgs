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
  scripts = (import ./scripts) { inherit pkgs; };
}
