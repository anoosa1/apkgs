# pkgs/scripts/linkhandler.nix
{
  pkgs,
  qndl
}:
pkgs.writeScriptBin "linkhandler.sh" ''
  #!${pkgs.dash}/bin/dash
  if [ -z "$1" ]; then
  	url="$(${pkgs.wl-clipboard}/bin/wl-copy -n)"
  else
  	url="$1"
  fi
  
  case "$url" in
  	*mkv|*webm|*mp4|*youtube.com/watch*|*youtube.com/playlist*|*youtube.com/shorts*|*youtu.be*|*hooktube.com*|*bitchute.com*|*videos.lukesmith.xyz*|*odysee.com*)
  		${pkgs.util-linux}/bin/setsid -f ${pkgs.mpv}/bin/mpv -quiet "$url" >/dev/null 2>&1 ;;
  	*png|*jpg|*jpe|*jpeg|*gif)
  		${pkgs.curl}/bin/curl -sL "$url" > "/tmp/$(${pkgs.toybox}/bin/echo "$url" | ${pkgs.toybox}/bin/sed "s/.*\///;s/%20/ /g")" && nsxiv -a "/tmp/$(${pkgs.toybox}/bin/echo "$url" | ${pkgs.toybox}/bin/sed "s/.*\///;s/%20/ /g")"  >/dev/null 2>&1 & ;;
  	*pdf|*cbz|*cbr)
  		${pkgs.curl}/bin/curl -sL "$url" > "/tmp/$(${pkgs.toybox}/bin/echo "$url" | ${pkgs.toybox}/bin/sed "s/.*\///;s/%20/ /g")" && zathura "/tmp/$(${pkgs.toybox}/bin/echo "$url" | ${pkgs.toybox}/bin/sed "s/.*\///;s/%20/ /g")"  >/dev/null 2>&1 & ;;
  	*mp3|*flac|*opus|*mp3?source*)
  		${qndl}/bin/qndl.sh "$url" '${pkgs.curl}/bin/curl -LO'  >/dev/null 2>&1 ;;
  	*)
  		[ -f "$url" ] && ${pkgs.util-linux}/bin/setsid -f "''${TERMINAL:-${pkgs.alacritty}/bin/alacritty}" -e "''${EDITOR:-${pkgs.neovim}/bin/nvim}" "$url" >/dev/null 2>&1 || ${pkgs.util-linux}/bin/setsid -f "$BROWSER" "$url" >/dev/null 2>&1
  esac
''
