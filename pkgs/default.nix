# pkgs/default.nix
{
  pkgs,
  nvf,
  ...
}:
{
  bat = pkgs.callPackage ./bat { bat = pkgs.bat; };
  comic-code = pkgs.callPackage ./comic-code {};
  font-awesome-pro = pkgs.callPackage ./font-awesome-pro {};
  kitty = pkgs.callPackage ./kitty { kitty = pkgs.kitty; };
  neovim = pkgs.callPackage ./neovim { inherit nvf; };
  scripts = (import ./scripts) { inherit pkgs; };
}
