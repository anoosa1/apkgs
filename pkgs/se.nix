# pkgs/scripts/se.nix
{
  lib,
  stdenvNoCC,
  pkgs
}:

stdenvNoCC.mkDerivation {
  pname = "se";
  version = "1.0";

  buildInputs = with pkgs; [
    dash
    fd
    skim
  ];

  dontUnpack = true;

  src = pkgs.writeTextFile {
    name = "se.sh";
    executable = true;
    text = ''
      #!/bin/sh
      choice="$( fd --type=file --base-directory=$XDG_BIN_HOME | sk)"
      [ -f "$XDG_BIN_HOME/$choice" ] && $EDITOR "$XDG_BIN_HOME/$choice"
    '';
  };

  installPhase = ''
    install -D $src $out/bin/se.sh
    sed -i "1s|.*|#!${pkgs.dash}/bin/dash|" $out/bin/se.sh
  '';

  meta = with lib; {
    description = "Script Edit";
    homepage = "https://github.com/anoosa1/apkgs";
    license = lib.licenses.gpl3;
    platforms = lib.platforms.all;
    maintainers = with maintainers; [ anoosa ];
  };
}
