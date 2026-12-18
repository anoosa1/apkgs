{
  perSystem = { pkgs, lib, ... }: {
    packages.dmenuunicode = pkgs.writeShellApplication {
      name = "dmenuunicode.sh";
      runtimeInputs = with pkgs; [ coreutils gnused dmenu wl-clipboard libnotify ];

      text = ''
        chosen=$(cut -d ';' -f1 ~/.local/share/larbs/chars/* | dmenu -i -l 30 | sed "s/ .*//")
        [ -n "$chosen" ] || exit 0
        printf "%s" "$chosen" | wl-copy --trim-newline
        notify-send "'$chosen' copied to clipboard." &
      '';

      meta = {
        description = "Unicode picker for dmenu";
        license = lib.licenses.gpl3Only;
        platforms = lib.platforms.linux;
      };
    };
  };
}
