{
  pkgs,
  ...
}:
{
  config = {
    vim = {
      keymaps = [
        {
          key = "<leader>h";
          mode = "n";
          silent = true;
          action = ":set number!<CR>:set relativenumber!<CR>";
        }
      ];

      binds = {
        whichKey = {
          enable = true;
        };
      };

      extraPlugins = {
        vimwiki = {
          package = pkgs.vimPlugins.vimwiki;
          setup = "vim.g.vimwiki_list = {{path = '~/docs/notes', syntax = 'markdown', ext = 'md'}}";
        };

        goyo = {
          package = pkgs.vimPlugins.goyo-vim;
          setup = "vim.keymap.set('n', '<leader>fy', ':Goyo<CR>', { desc = 'Toggle Goyo' })";
        };
      };

      telescope = {
        enable = true;
      };

      languages = {
        markdown = {
          enable = true;

          extensions = {
            render-markdown-nvim = {
              enable = true;
            };
          };

          format = {
            enable = true;
          };

          treesitter = {
            enable = true;
          };
        };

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

      utility = {
        images = {
          image-nvim = {
            enable = true;

            setupOpts = {
              backend = "kitty";

              integrations = {
                markdown = {
                  enable = true;
                  downloadRemoteImages = true;
                  onlyRenderAtCursor = true;
                };
              };
            };
          };
        };
      };
    };
  };
}
