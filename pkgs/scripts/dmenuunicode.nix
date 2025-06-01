# pkgs/scripts/dmenuunicode.nix
{
  lib,
  stdenvNoCC,
  pkgs
}:

stdenvNoCC.mkDerivation {
  pname = "dmenuunicode";
  version = "1.0";

  buildInputs = with pkgs; [
    dash
    toybox
    dmenu
    libnotify
    wl-clipboard
  ];

  dontUnpack = true;

  src = pkgs.writeTextFile {
    name = "dmenuunicode.sh";
    executable = true;
    text = ''
      #!/bin/sh
      chosen=$(cut -d ';' -f1 ~/.local/share/larbs/chars/* | dmenu -i -l 30 | sed "s/ .*//")
      [ -z "$chosen" ] && exit
      printf "%s" "$chosen" | wl-copy --trim-newline
      notify-send "'$chosen' copied to clipboard." &
    '';
  };

  installPhase = ''
    install -D $src $out/bin/dmenuunicode.sh
    sed -i "1s|.*|#!${pkgs.dash}/bin/dash|" $out/bin/dmenuunicode.sh
  '';

  meta = with lib; {
    description = "Emoji (d)menu";
    homepage = "https://github.com/anoosa1/apkgs";
    license = lib.licenses.gpl3;
    platforms = lib.platforms.all;
    maintainers = with maintainers; [ anoosa ];
  };
}
