# pkgs/scripts/dmenuscreenshot.nix
{
  pkgs
}:
pkgs.writeScriptBin "dmenuscreenshot.sh" ''
  #!${pkgs.dash}/bin/dash
  output="''${XDG_PICTURES_DIR:-$HOME/Pictures}/Screenshot_$(${pkgs.toybox}/bin/date '+%Y%m%d-%H%M%S').png"
  copy_cmd="${pkgs.wl-clipboard}/bin/wl-copy --trim-newline --type image/png"
  ss_cmd="${pkgs.grim}/bin/grim"
  dmenu_cmd="${pkgs.dmenu}/bin/dmenu -l 6 -i"
  
  case "$(printf "a selected area\\nfull screen\\na selected area (copy)\\nfull screen (copy)" | $dmenu_cmd -p "Screenshot which area?")" in
      "a selected area") $ss_cmd -g "$(${pkgs.slurp}/bin/slurp)" "$output" ;;
      "full screen") $ss_cmd "$output" ;;
      "a selected area (copy)") $ss_cmd -g "$(${pkgs.slurp}/bin/slurp)" | $copy_cmd ;;
      "full screen (copy)") $ss_cmd | $copy_cmd ;;
  esac
''
