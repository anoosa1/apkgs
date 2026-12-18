{ inputs, ... }: {
  perSystem = { pkgs, lib, ... }: {
    packages."4get" = pkgs.stdenvNoCC.mkDerivation {
      pname = "4get";
      version = "10-unstable-2026-12-15";

      src = inputs.fourget;

      dontUnpack = true;
      dontConfigure = true;
      dontBuild = true;

      installPhase = ''
        mkdir -p $out/share/4get
        cp -r "$src"/. "$out/share/4get/"
      '';

      meta = with lib; {
        description = "4get is a proxy search engine that doesn't suck";
        homepage = "https://4get.ca/";
        license = licenses.agpl3Plus;
        platforms = platforms.all;
      };
    };
  };
}
