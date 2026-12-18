# Voice chat uses miniaudio, which dlopens libpulse and libasound at runtime.
{ inputs, ... }: {
  perSystem = { pkgs, lib, ... }: {
    packages.discordo = pkgs.buildGoModule {
      pname = "discordo";
      version = "0-unstable-2026-11-17";

      src = inputs.discordo;

      vendorHash = "sha256-7M1jZvuhT58TwcXe78TOuwWh6yRIfmcGgP+2P8ssv2A=";

      env.CGO_ENABLED = 1;

      ldflags = [
        "-s"
      ];

      nativeBuildInputs = [
        pkgs.makeWrapper
      ];

      buildInputs = [
        pkgs.libx11
      ];

      postInstall = ''
        wrapProgram $out/bin/discordo \
          --prefix PATH : "${lib.makeBinPath [ pkgs.wl-clipboard ]}" \
          --prefix LD_LIBRARY_PATH : "${lib.makeLibraryPath [ pkgs.libpulseaudio pkgs.alsa-lib pkgs.pipewire ]}"
      '';

      meta = with lib; {
        description = "Lightweight, secure, and feature-rich Discord terminal client (with voice chat)";
        homepage = "https://github.com/ayn2op/discordo";
        license = licenses.gpl3Plus;
        platforms = platforms.linux;
        mainProgram = "discordo";
      };
    };
  };
}
