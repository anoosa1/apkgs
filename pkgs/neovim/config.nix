{
  pkgs,
  ...
}:
{
  config = {
    vim = {
      telescope = {
        enable = true;
      };

      notes = {
        neorg = {
          enable = true;

          treesitter = {
            enable = true;
          };
        };
      };

      languages = {
        nix = {
          enable = true;

          extraDiagnostics = {
            enable = true;
          };

          format = {
            enable = true;
          };

          lsp = {
            enable = true;
            package = pkgs.nixd;
            server = "nixd";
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

      options = {
        shiftwidth = 2;
      };
    };
  };
}
