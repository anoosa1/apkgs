{ config, ... }: {
  perSystem = { pkgs, atkBuild, ... }: let
    inherit (atkBuild) runtimeLibs fontEnv jpegStatic;
  in {
    packages.atk = atkBuild.mkPackage (atkBuild.jpegEnv // {
      pname = "atk";
      cargoBuildFlags = [ "-p" "atk-examples" "--bin" "atk" ];
      cargoTestFlags = [ "--workspace" ];
      buildInputs = runtimeLibs ++ [ jpegStatic ];
      inherit (fontEnv) ATK_LATIN_FONT ATK_ARABIC_FONT ATK_EMOJI_FONT;
      doCheck = true;

      postInstall = ''
        wrapProgram "$out/bin/atk" \
          --inherit-argv0 \
          --set-default ATK_LATIN_FONT "${fontEnv.ATK_LATIN_FONT}" \
          --set-default ATK_ARABIC_FONT "${fontEnv.ATK_ARABIC_FONT}" \
          --set-default ATK_EMOJI_FONT "${fontEnv.ATK_EMOJI_FONT}" \
          --suffix LD_LIBRARY_PATH : "${pkgs.lib.makeLibraryPath runtimeLibs}"

        for applet in \
          clock \
          calculator \
          shell \
          status-bar \
          quick-settings \
          widget-gallery \
          settings \
          theme \
          export-gtk-css \
          warm-cache \
          launch-verify \
          amenu \
          amenu-run \
          amenu-app-run \
          amenu-pinentry \
          aview
        do
          ln -s atk "$out/bin/atk-$applet"
        done

        install -Dm644 assets/icon.svg "$out/share/icons/hicolor/scalable/apps/atk.svg"
        mkdir -p "$out/lib/systemd/user"

        cat > "$out/lib/systemd/user/atk-warm-cache.service" <<EOF
        [Unit]
        Description=Prewarm atk binary and persistent GPU shader cache

        [Service]
        Type=oneshot
        ExecStart=$out/bin/atk warm-cache

        [Install]
        WantedBy=graphical-session.target
        EOF

        cat > "$out/lib/systemd/user/atk-export-gtk-css.service" <<EOF
        [Unit]
        Description=Export atk Material 3 tokens as GTK 3 and GTK 4 CSS

        [Service]
        Type=oneshot
        ExecStart=$out/bin/atk export-gtk-css

        [Install]
        WantedBy=graphical-session.target
        EOF

        cat > "$out/lib/systemd/user/atk-shell.service" <<EOF
        [Unit]
        Description=atk Wayland shell
        After=graphical-session.target atk-warm-cache.service

        [Service]
        Type=simple
        ExecStart=$out/bin/atk-shell
        Restart=on-failure

        [Install]
        WantedBy=graphical-session.target
        EOF
      '';

      meta = with pkgs.lib; {
        description = "Fast, lightweight Rust UI toolkit and Wayland shell/app suite";
        # GPL-3.0-or-later as a whole: the `aview` applet ports nsxiv (GPL-2.0-or-later).
        license = with licenses; [
          mit
          asl20
          gpl3Plus
        ];
        mainProgram = "atk";
        platforms = config.systems;
      };
    });
  };
}
