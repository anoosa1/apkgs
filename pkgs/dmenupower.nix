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
      
      case "$(printf " lock\n exit niri\n hibernate\n reboot\n shutdown\n sleep" | dmenu -i -p 'Action: ')" in
      	" lock") rmpc pause; swaylock ;;
      	" exit niri") niri msg action quit ;;
      	" hibernate") swaylock; systemctl hibernate -i ;;
      	" sleep") swaylock; systemctl suspend -i ;;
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
      --prefix PATH : "${lib.makeBinPath [ pkgs.rmpc pkgs.wireplumber pkgs.waylock ]}"
  '';

  meta = with lib; {
    description = "Power (d)menu.";
    homepage = "https://github.com/anoosa1/apkgs";
    license = lib.licenses.gpl3;
    platforms = lib.platforms.all;
    maintainers = with maintainers; [ anoosa ];
  };
}
