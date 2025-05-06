# ./pkgs/comic-code/default.nix
{
  lib,
  stdenvNoCC,
}:

stdenvNoCC.mkDerivation {
  pname = "comic-code";
  version = "1.0";

  src = ./.;

  dontUnpack = true;
  dontConfigure = true;
  dontBuild = true;

  installPhase = ''
    runHook preInstall
    install -Dm444 --target $out/share/fonts/opentype $src/*.otf
    runHook postInstall
  '';

  meta = with lib; {
    description = "Comic Code programming font (paid)";
    homepage = "https://tosche.net/fonts/comic-code";
    license = lib.licenses.unfree;
    platforms = lib.platforms.all;
    maintainers = with maintainers; [ anoosa ];
  };
}
