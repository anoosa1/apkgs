# pkgs/scripts/qndl.nix
{
  lib,
  stdenvNoCC,
  pkgs
}:

stdenvNoCC.mkDerivation {
  pname = "qndl";
  version = "1.0";

  buildInputs = with pkgs; [
    dash
    yt-dlp
    libnotify
    ts
  ];

  dontUnpack = true;

  src = pkgs.writeTextFile {
    name = "qndl.sh";
    executable = true;
    text = ''
      #!/bin/sh
      [ -z "$1" ] && exit
      base="$(basename "$1")"
      notify-send "⏳ Queuing $base..."
      cmd="$2"
      [ -z "$cmd" ] && cmd="yt-dlp --embed-metadata -ic"
      idnum="$(ts $cmd "$1")"
      realname="$(echo "$base" | sed "s/?\(source\|dest\).*//;s/%20/ /g")"
      ts -D "$idnum" mv "$base" "$realname"
      ts -D "$idnum" notify-send "👍 $realname done."
    '';
  };

  installPhase = ''
    install -D $src $out/bin/qndl.sh
    sed -i "1s|.*|#!${pkgs.dash}/bin/dash|" $out/bin/qndl.sh
  '';

  meta = with lib; {
    description = "Queue and download";
    homepage = "https://github.com/anoosa1/apkgs";
    license = lib.licenses.gpl3;
    platforms = lib.platforms.all;
    maintainers = with maintainers; [ anoosa ];
  };
}
