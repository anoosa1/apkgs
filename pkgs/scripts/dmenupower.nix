# pkgs/scripts/dmenupower.nix
{
  lib,
  stdenvNoCC,
  pkgs
}:

stdenvNoCC.mkDerivation {
  pname = "dmenupower";
  version = "1.0";

  buildInputs = with pkgs; [
    dash
    rmpc
    wireplumber
    waylock
    river
  ];

  dontUnpack = true;

  src = pkgs.writeTextFile {
    name = "dmenupower.sh";
    executable = true;
    text = ''
      #/bin/sh
      lock(){
          rmpc pause
          wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle
          waylock
          wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle
      }
      
      case "$(printf " lock\n exit river\n hibernate\n reboot\n shutdown\n sleep" | dmenu -i -p 'Action: ')" in
      	" lock") lock ;;
      	" exit river") riverctl exit ;;
      	" hibernate") waylock; systemctl hibernate -i ;;
      	" sleep") waylock; systemctl suspend -i ;;
      	" reboot") systemctl reboot -i ;;
      	" shutdown") systemctl poweroff -i ;;
      	*) exit 1 ;;
      esac
    '';
  };

  installPhase = ''
    install -D $src $out/bin/dmenupower.sh
    sed -i "1s|.*|#!${pkgs.dash}/bin/dash|" $out/bin/dmenupower.sh
  '';

  meta = with lib; {
    description = "Power (d)menu.";
    homepage = "https://github.com/anoosa1/apkgs";
    license = lib.licenses.gpl3;
    platforms = lib.platforms.all;
    maintainers = with maintainers; [ anoosa ];
  };
}
