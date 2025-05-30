# pkgs/scripts/dmenuunicode.nix
{
  pkgs
}:
pkgs.writeScriptBin "dmenuunicode.sh" ''
  #!${pkgs.dash}/bin/dash
  chosen=$(${pkgs.toybox}/bin/cut -d ';' -f1 ~/.local/share/larbs/chars/* | ${pkgs.dmenu}/bin/dmenu -i -l 30 | ${pkgs.toybox}/bin/sed "s/ .*//")
  [ -z "$chosen" ] && exit
  ${pkgs.toybox}/bin/printf "%s" "$chosen" | ${pkgs.wl-clipboard}/bin/wl-copy --trim-newline
  ${pkgs.libnotify}/bin/notify-send "'$chosen' copied to clipboard." &
''
