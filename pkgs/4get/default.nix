# ./pkgs/4get/default.nix
{
  lib,
  stdenvNoCC,
  fetchFromGitea,
}:

stdenvNoCC.mkDerivation {
  pname = "4get";
  version = "1.0";

  src = fetchFromGitea {
    domain = "git.lolcat.ca";
    owner = "lolcat";
    repo = "4get";
    rev = "master"; 
    sha256 = "sha256-qisPC2J3a26r4Dg3Gp783B2FxzougezB7Xg2E2iuDtw=";
  };

  dontUnpack = true;
  dontConfigure = true;
  dontBuild = true;

  installPhase = ''
    mkdir -p $out/share/4get
    cp -r $src $out/share/4get
  '';

  meta = with lib; {
    description = "4get is a proxy search engine that doesn't suck";
    homepage = "https://4get.ca/";
    license = lib.licenses.agpl3Plus;
    platforms = lib.platforms.all;
    maintainers = with maintainers; [ anoosa ];
  };
}
