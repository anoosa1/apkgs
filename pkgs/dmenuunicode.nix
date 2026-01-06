# pkgs/scripts/dmenuunicode.nix
{
  lib,
  stdenvNoCC,
  pkgs
}:

stdenvNoCC.mkDerivation {
  pname = "dmenuunicode";
  version = "1.0";

  nativeBuildInputs = [
    pkgs.makeWrapper
  ];

  buildInputs = [
    pkgs.dash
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
    local name="dmenuunicode.sh"

    install -D $src $out/bin/$name

    substituteInPlace $out/bin/$name \
      --replace-warn "/bin/sh" "${pkgs.dash}/bin/dash"

    wrapProgram $out/bin/$name \
      --prefix PATH : "${lib.makeBinPath [ pkgs.wl-clipboard pkgs.dmenu pkgs.libnotify ]}"
  '';

  meta = with lib; {
    description = "Emoji (d)menu";
    homepage = "https://github.com/anoosa1/apkgs";
    license = lib.licenses.gpl3;
    platforms = lib.platforms.all;
    maintainers = with maintainers; [ anoosa ];
  };
}
