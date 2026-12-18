{
  perSystem = { pkgs, lib, ... }: {
    packages.bat = pkgs.symlinkJoin {
      name = "bat";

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
        mainProgram = "bat";
        description = "Bat program with custom config.";
        homepage = "https://github.com/sharkdp/bat";
        license = licenses.mit;
        platforms = platforms.all;
      };
    };
  };
}
