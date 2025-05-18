# pkgs/scripts/default.nix
{
  pkgs
}:
{
  se = pkgs.callPackage ./se.nix {};
}
