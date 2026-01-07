# pkgs/scripts/handler.nix
{
  lib,
  stdenvNoCC,
  pkgs
}:

stdenvNoCC.mkDerivation {
  pname = "handler";
  version = "1.0";

  nativeBuildInputs = [
    pkgs.makeWrapper
  ];

  buildInputs = [
    pkgs.dash
  ];

  dontUnpack = true;

  src = ./scripts/handler.sh;

  installPhase = ''
    local name="handler.sh"

    install -D $src $out/bin/$name

    substituteInPlace $out/bin/$name \
      --replace-warn "/bin/sh" "${pkgs.dash}/bin/dash"

    wrapProgram $out/bin/$name \
      --prefix PATH : "${lib.makeBinPath [ pkgs.dash pkgs.yt-dlp pkgs.libnotify pkgs.wl-clipboard pkgs.curlMinimal pkgs.mpv pkgs.nsxiv pkgs.elinks pkgs.zathura pkgs.ts ]}"
  '';

  meta = with lib; {
    description = "Queue and download";
    homepage = "https://github.com/anoosa1/apkgs";
    license = lib.licenses.gpl3;
    platforms = lib.platforms.all;
    maintainers = with maintainers; [ anoosa ];
  };
}
