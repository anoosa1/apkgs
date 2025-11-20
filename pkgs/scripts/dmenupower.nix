# pkgs/scripts/dmenupower.nix
{
  pkgs
}:
pkgs.writeScriptBin "dmenupower.sh" ''
  #!${pkgs.dash}/bin/dash
  lock(){
      ${pkgs.rmpc}/bin/rmpc pause
      ${pkgs.wireplumber}/bin/wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle
      ${pkgs.waylock}/bin/waylock
      ${pkgs.wireplumber}/bin/wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle
  }
  
  case "$(printf " lock\n exit river\n hibernate\n reboot\n shutdown\n sleep" | dmenu -i -p 'Action: ')" in
  	" lock") lock ;;
  	" exit river") ${pkgs.river}/bin/riverctl exit ;;
  	" hibernate") ${pkgs.waylock}/bin/waylock; systemctl hibernate -i ;;
  	" sleep") ${pkgs.waylock}/bin/waylock; systemctl suspend -i ;;
  	" reboot") systemctl reboot -i ;;
  	" shutdown") systemctl poweroff -i ;;
  	*) exit 1 ;;
  esac
''
