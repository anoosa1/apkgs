{ inputs, ... }: {
  perSystem = { pkgs, ... }: {
    packages.neovim = (inputs.nvf.lib.neovimConfiguration {
      inherit pkgs;
      modules = [ ./_config.nix ];
    }).neovim;
  };
}
