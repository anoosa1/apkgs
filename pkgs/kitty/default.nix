# ./pkgs/kitty/default.nix
{
  lib,
  pkgs,
  kitty,
}:

pkgs.symlinkJoin {
  name = "kitty";

  paths = [ kitty ];
  nativeBuildInputs = [ pkgs.makeWrapper ];

  dontConfigure = true;
  dontBuild = true;
  dontUnpack = true;

  postBuild =
    let
      configFile = pkgs.writeText "kitty.conf" ''
        font_family Comic Code
        font_size 16
        theme gruvbox-dark-hard
        background_opacity 0.8
        scrollback_lines 5000
        window_padding_width 10

        selection_foreground #ebdbb2
        selection_background #d65d0e
        
        background #1d2021
        foreground #ebdbb2
        
        color0 #3c3836
        color1 #cc241d
        color2 #98971a
        color3 #d79921
        color4 #458588
        color5 #b16286
        color6 #689d6a
        color7 #a89984
        color8 #928374
        color9 #fb4934
        color10 #b8bb26
        color11 #fabd2f
        color12 #83a598
        color13 #d3869b
        color14 #8ec07c
        color15 #fbf1c7
        
        cursor #bdae93
        cursor_text_color #665c54
        
        url_color #458588
        
        active_tab_foreground #eeeeee
        active_tab_background #d65d0e
        inactive_tab_foreground #ebdbb2
        inactive_tab_background #171a1a
      '';
    in ''
    mkdir -p $out/bin

    wrapProgram $out/bin/kitty \
      --append-flags "--config ${configFile}"
  '';

  meta = with lib; {
    description = "Kitty terminal with custom config.";
    homepage = "https://github.com/kovidgoyal/kitty";
    license = lib.licenses.gpl3;
    platforms = lib.platforms.all;
    maintainers = with maintainers; [ anoosa ];
  };
}
