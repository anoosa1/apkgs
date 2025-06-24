# pkgs/scripts/dmenupower.nix
{
  lib,
  stdenvNoCC,
  pkgs
}:

stdenvNoCC.mkDerivation {
  pname = "dmenupower";
  version = "1.0";

  nativeBuildInputs = [
    pkgs.makeWrapper
  ];

  buildInputs = [
    pkgs.dash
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
    local name="dmenupower.sh"

    install -D $src $out/bin/$name

    substituteInPlace $out/bin/$name \
      --replace-warn "/bin/sh" "${pkgs.dash}/bin/dash"

    wrapProgram $out/bin/$name \
      --prefix PATH : "${lib.makeBinPath [ pkgs.rmpc pkgs.wireplumber pkgs.waylock pkgs.river ]}"
  '';

  meta = with lib; {
    description = "Power (d)menu.";
    homepage = "https://github.com/anoosa1/apkgs";
    license = lib.licenses.gpl3;
    platforms = lib.platforms.all;
    maintainers = with maintainers; [ anoosa ];
  };
}
