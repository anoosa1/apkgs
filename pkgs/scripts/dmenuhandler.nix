# pkgs/scripts/dmenuhandler.nix
{
  pkgs,
  qndl
}:
pkgs.writeScriptBin "dmenuhandler.sh" ''
  #!${pkgs.dash}/bin/dash
  feed="''${1:-$(${pkgs.toybox}/bin/true | ${pkgs.dmenu}/bin/dmenu -p 'Paste URL or file path')}"
  
  case "$(${pkgs.toybox}/bin/printf "Copy URL\\nnsxiv\\nsetbg\\nPDF\\nbrowser\\nlynx\\nelinks\\nnvim\\nMPV\\nMPV loop\\nMPV float\\nQueue download\\nQueue yt-dlp\\nQueue yt-dlp audio" | ${pkgs.dmenu}/bin/dmenu -i -p "Open it with?")" in
  	"Copy URL") ${pkgs.toybox}/bin/echo "$feed" | ${pkgs.wl-clipboard}/bin/wl-copy -n ;;
  	"MPV") ${pkgs.util-linux}/bin/setsid -f -- ${pkgs.mpv}/bin/mpv -quiet "$feed" >/dev/null 2>&1 ;;
  	"MPV loop") ${pkgs.util-linux}/bin/setsid -f -- ${pkgs.mpv}/bin/mpv -quiet --loop "$feed" >/dev/null 2>&1 ;;
  	"MPV float") ${pkgs.util-linux}/bin/setsid -f -- "''${TERMINAL:-${pkgs.alacritty}/bin/alacritty}" -e ${pkgs.mpv}/bin/mpv --geometry=+0-0 --autofit=30%  --title="mpvfloat" "$feed" >/dev/null 2>&1 ;;
  	"Queue yt-dlp") ${qndl}/bin/qndl.sh "$feed" >/dev/null 2>&1 ;;
  	"Queue yt-dlp audio") ${qndl}/bin/qndl.sh "$feed" '${pkgs.yt-dlp}/bin/yt-dlp -o "%(title)s.%(ext)s" -f bestaudio --embed-metadata --restrict-filenames' ;;
  	"Queue download") ${qndl}/bin/qndl.sh "$feed" '${pkgs.curl}/bin/curl -LO' >/dev/null 2>&1 ;;
  	"PDF") ${pkgs.curl}/bin/curl -sL "$feed" > "/tmp/$(${pkgs.toybox}/bin/echo "$feed" | ${pkgs.toybox}/bin/sed "s|.*/||;s/%20/ /g")" && ${pkgs.zathura}/bin/zathura "/tmp/$(${pkgs.toybox}/bin/echo "$feed" | ${pkgs.toybox}/bin/sed "s|.*/||;s/%20/ /g")"  >/dev/null 2>&1 ;;
  	"nsxiv") ${pkgs.curl}/bin/curl -sL "$feed" > "/tmp/$(${pkgs.toybox}/bin/echo "$feed" | ${pkgs.toybox}/bin/sed "s|.*/||;s/%20/ /g")" && ${pkgs.nsxiv}/bin/nsxiv -a "/tmp/$(${pkgs.toybox}/bin/echo "$feed" | ${pkgs.toybox}/bin/sed "s|.*/||;s/%20/ /g")"  >/dev/null 2>&1 ;;
  	"nvim") ${pkgs.curl}/bin/curl -sL "$feed" > "/tmp/$(${pkgs.toybox}/bin/echo "$feed" | ${pkgs.toybox}/bin/sed "s|.*/||;s/%20/ /g")" && ${pkgs.util-linux}/bin/setsid -f -- "''${TERMINAL:-${pkgs.alacritty}/bin/alacritty}" -e "$\{EDITOR:-${pkgs.neovim}/bin/nvim}" "/tmp/$(${pkgs.toybox}/bin/echo "$feed" | ${pkgs.toybox}/bin/sed "s|.*/||;s/%20/ /g")"  >/dev/null 2>&1 ;;
  	"setbg") ${pkgs.curl}/bin/curl -L "$feed" > $WALLPAPER >/dev/null 2>&1 ;;
  	"browser") ${pkgs.util-linux}/bin/setsid -f -- "$BROWSER" "$feed" >/dev/null 2>&1 ;;
  	"lynx") ''${TERMINAL:-${pkgs.alacritty}/bin/alacritty} -e ${pkgs.lynx}/bin/lynx "$feed" >/dev/null 2>&1 ;;
  	"elinks") ''${TERMINAL:-${pkgs.alacritty}/bin/alacritty} -e ${pkgs.elinks}/bin/elinks "$feed" >/dev/null 2>&1 ;;
  esac
''
