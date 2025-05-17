# pkgs/anoosavim/default.nix
{
  pkgs,
  nvf,
  ...
}:
(nvf.lib.neovimConfiguration {
  inherit pkgs;

  modules = [
    ./config.nix
  ];
})
.neovim
