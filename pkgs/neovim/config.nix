{
  pkgs,
  ...
}:
{
  config = {
    vim = {
      languages = {
        nix = {
          enable = true;

          format = {
            enable = true;
          };

          lsp = {
            enable = true;
          };

          treesitter = {
            enable = true;
          };
        };
      };

      theme = {
        enable = true;
        name = "nord";
        style = "dark";
        transparent = true;
      };
    };
  };
}

