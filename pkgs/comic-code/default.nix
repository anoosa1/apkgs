{ inputs, ... }: {
  perSystem = { pkgs, lib, ... }: {
    packages.comic-code = pkgs.stdenvNoCC.mkDerivation {
      pname = "comic-code";
      version = "1.0";

      src = inputs.comic-code;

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
        license = licenses.unfree;
        platforms = platforms.all;
      };
    };
  };
}
