# pkgs/scripts/dmenuscreenshot.nix
{
  lib,
  stdenvNoCC,
  pkgs
}:

stdenvNoCC.mkDerivation {
  pname = "dmenuscreentshot";
  version = "1.0";

  nativeBuildInputs = [
    pkgs.makeWrapper
  ];

  buildInputs = [
    pkgs.dash
  ];

  dontUnpack = true;

  src = pkgs.writeTextFile {
    name = "dmenuscreenshot.sh";
    executable = true;
    text = ''
      #!/bin/sh
      output="''${XDG_PICTURES_DIR:-$HOME/Pictures}/Screenshot_$(date '+%Y%m%d-%H%M%S').png"
      
      case "$(printf "a selected area\\nfull screen\\na selected area (copy)\\nfull screen (copy)" | dmenu -l 6 -i -p "Screenshot which area?")" in
          "a selected area") grim -g "$(slurp)" "$output" ;;
          "full screen") grim "$output" ;;
          "a selected area (copy)") grim -g "$(slurp)" - | wl-copy ;;
          "full screen (copy)") grim - | wl-copy ;;
      esac
    '';
  };

  installPhase = ''
    local name="dmenuscreenshot.sh"

    install -D $src $out/bin/$name

    substituteInPlace $out/bin/$name \
      --replace-warn "/bin/sh" "${pkgs.dash}/bin/dash"

    wrapProgram $out/bin/$name \
      --prefix PATH : "${lib.makeBinPath [ pkgs.wl-clipboard pkgs.grim pkgs.dmenu pkgs.slurp ]}"
  '';

  meta = with lib; {
    description = "Screenshot (d)menu";
    homepage = "https://github.com/anoosa1/apkgs";
    license = lib.licenses.gpl3;
    platforms = lib.platforms.all;
    maintainers = with maintainers; [ anoosa ];
  };
}
