{ inputs, theme, ... }: {
  flake.wrappers.alacritty = { pkgs, ... }: {
    imports = [ inputs.wrappers.lib.wrapperModules.alacritty ];

    settings = {
      colors = {
        draw_bold_text_with_bright_colors = true;

        primary = {
          background = theme.base00;
          foreground = theme.base07;
        };

        cursor = {
          text = theme.base00;
          cursor = theme.base07;
        };

        normal = {
          black   = theme.base00;
          red     = theme.base08;
          green   = theme.base0B;
          yellow  = theme.base0A;
          blue    = theme.base0D;
          magenta = theme.base0E;
          cyan    = theme.base0C;
          white   = theme.base05;
        };

        bright = {
          black   = theme.base03;
          red     = theme.base08;
          green   = theme.base0B;
          yellow  = theme.base0A;
          blue    = theme.base0D;
          magenta = theme.base0E;
          cyan    = theme.base0C;
          white   = theme.base07;
        };
      };

      font = {
        size = 16;

        normal = {
          family = "Comic Code";
          style = "Regular";
        };

        bold = {
          family = "Comic Code";
          style = "Bold";
        };

        italic = {
          family = "Comic Code";
          style = "Italic";
        };

        bold_italic = {
          family = "Comic Code";
          style = "Bold Italic";
        };
      };

      terminal = {
        shell = {
          program = pkgs.lib.getExe pkgs.zsh;
          args = [ "-l" ];
        };
      };

      window = {
        opacity = 0.9;

        padding = {
          x = 10;
          y = 10;
        };
      };
    };
  };
}
