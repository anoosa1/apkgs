# ./pkgs/bat/default.nix
{
  lib,
  pkgs,
}:

pkgs.symlinkJoin {
  name = "bat-anoosa";

  paths = [ pkgs.bat ];
  nativeBuildInputs = [ pkgs.makeWrapper ];

  dontConfigure = true;
  dontBuild = true;
  dontUnpack = true;

  postBuild = ''
    mkdir -p $out/bin

    wrapProgram $out/bin/bat \
      --append-flags "--pager='less -FR' --theme=gruvbox-dark"
  '';

  meta = with lib; {
    description = "Bat program with custom config.";
    homepage = "https://github.com/sharkdp/bat";
    license = lib.licenses.mit;
    platforms = lib.platforms.all;
    maintainers = with maintainers; [ anoosa ];
  };
}
