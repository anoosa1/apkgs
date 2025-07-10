# ./pkgs/font-awesome-pro/default.nix
{
  lib,
  stdenvNoCC,
}:

stdenvNoCC.mkDerivation {
  pname = "font-awesome-pro";
  version = "6.0";

  src = ./.;

  dontUnpack = true;
  dontConfigure = true;
  dontBuild = true;

  installPhase = ''
    runHook preInstall
    install -Dm444 --target $out/share/fonts/opentype $src/*.otf
    install -Dm444 --target $out/share/fonts/truetype $src/*.ttf
    runHook postInstall
  '';

  meta = with lib; {
    description = "Font Awesome Pro 5 font (paid)";
    homepage = "http://fontawesome.com";
    license = lib.licenses.unfree;
    platforms = lib.platforms.all;
    maintainers = with maintainers; [ anoosa ];
  };
}
