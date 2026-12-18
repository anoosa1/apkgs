{ inputs, ... }: {
  perSystem = { pkgs, lib, ... }: let
    version = "0.4.0";

    src = inputs.wptui;

    # whatsmeow bridge, linked statically into the Rust binary
    whatsrust-libgo = pkgs.buildGoModule {
      pname = "whatsrust-libgo";
      inherit version src;

      sourceRoot = "source/whatsrust/lib";

      vendorHash = "sha256-jggrkZtUxZeLXW1H41cCmQQHFR5ItNO3tFxEVjqS8gc=";

      buildPhase = ''
        runHook preBuild

        go build -buildmode=c-archive -o libgo.a

        runHook postBuild
      '';

      installPhase = ''
        runHook preInstall

        install -Dm644 libgo.a $out/lib/libgo.a

        runHook postInstall
      '';

      doCheck = false;
    };
  in {
    packages.wptui = pkgs.rustPlatform.buildRustPackage {
      pname = "wptui";
      inherit version src;

      cargoHash = "sha256-wAV23HGwGANE6Wjq+IqkZx5ZB65V9nmLDKWXw+/6f1w=";

      env.WHATSRUST_LIBGO = "${whatsrust-libgo}/lib/libgo.a";

      nativeBuildInputs = [
        pkgs.pkg-config
      ];

      buildInputs = [
        pkgs.alsa-lib
        pkgs.chafa
        pkgs.glib
        pkgs.wayland
        pkgs.mpv
        pkgs.sqlite
      ];

      meta = with lib; {
        description = "Keyboard-driven WhatsApp client for the terminal";
        homepage = "https://github.com/Andiveli/wptui";
        license = licenses.mit;
        platforms = platforms.linux;
        mainProgram = "wp-tui";
      };
    };
  };
}
