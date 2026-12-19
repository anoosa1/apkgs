{ inputs, ... }: {
  perSystem = { pkgs, lib, ... }: {
    packages.font-awesome-pro = pkgs.stdenvNoCC.mkDerivation {
      pname = "font-awesome-pro";
      version = "6.0";

      src = inputs.font-awesome-pro;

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
        description = "Font Awesome Pro 5 and 6 fonts";
        homepage = "http://fontawesome.com";
        license = licenses.unfree;
        platforms = platforms.all;
      };
    };
  };
}
