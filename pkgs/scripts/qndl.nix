# pkgs/scripts/qndl.nix
{
  pkgs
}:
pkgs.writeScriptBin "qndl.sh" ''
  #!${pkgs.dash}/bin/dash
  [ -z "$1" ] && exit
  base="$(${pkgs.toybox}/bin/basename "$1")"
  ${pkgs.libnotify}/bin/notify-send "⏳ Queuing $base..."
  cmd="$2"
  [ -z "$cmd" ] && cmd="${pkgs.yt-dlp}/bin/yt-dlp --embed-metadata -ic"
  idnum="$(${pkgs.ts}/bin/ts $cmd "$1")"
  realname="$(echo "$base" | ${pkgs.toybox}/bin/sed "s/?\(source\|dest\).*//;s/%20/ /g")"
  ${pkgs.ts}/bin/ts -D "$idnum" mv "$base" "$realname"
  ${pkgs.ts}/bin/ts -D "$idnum" ${pkgs.libnotify}/bin/notify-send "👍 $realname done."
''
