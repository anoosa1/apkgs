{ config, ... }: {
  perSystem = { pkgs, lib, atkBuild, self', ... }: let
    inherit (atkBuild) viewerLibs aviewFontEnv;
  in {
    # greetd handles authentication, so the greeter needs no PAM of its own.
    packages.atk-greeter-unwrapped = atkBuild.mkPackage {
      pname = "atk-greeter";
      cargoBuildFlags = [ "-p" "atk-greeter" "--bin" "atk-greeter" ];
      cargoTestFlags = [ "-p" "atk-greeter" ];
      doCheck = true;
      buildInputs = viewerLibs;
      inherit (aviewFontEnv) ATK_LATIN_FONT ATK_ARABIC_FONT;

      postInstall = ''
        strip --strip-all "$out/bin/atk-greeter"
        wrapProgram "$out/bin/atk-greeter" \
          --set-default ATK_LATIN_FONT "${aviewFontEnv.ATK_LATIN_FONT}" \
          --set-default ATK_ARABIC_FONT "${aviewFontEnv.ATK_ARABIC_FONT}" \
          --suffix LD_LIBRARY_PATH : "${lib.makeLibraryPath viewerLibs}"
      '';

      meta = with lib; {
        description = "Wayland login greeter for greetd, built on atk";
        license = with licenses; [
          mit
          asl20
        ];
        mainProgram = "atk-greeter";
        platforms = config.systems;
      };
    };

    packages.atk-greeter = pkgs.symlinkJoin {
      name = "atk-greeter";
      paths = [ self'.packages.atk-greeter-unwrapped ];
      nativeBuildInputs = [ pkgs.makeWrapper ];

      postBuild = ''
        wrapProgram $out/bin/atk-greeter \
          --set-default ATK_LATIN_FONT "${self'.packages.comic-code}/share/fonts/opentype/Comic Code.otf" \
          --set-default ATK_ARABIC_FONT "${pkgs.noto-fonts}/share/fonts/noto/NotoSansArabic.ttf"
      '';

      meta = {
        inherit (self'.packages.atk-greeter-unwrapped.meta) mainProgram description license platforms;
      };
    };
  };
}
