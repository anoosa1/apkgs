{ inputs, config, ... }: {
  perSystem = { pkgs, lib, atkBuild, ... }: let
    runtimeLibs = with pkgs; [
      wayland
      libxkbcommon
      libglvnd
      mesa
      fontconfig
      freetype
      expat
      zlib
      bzip2
      libpng
      brotli
      linux-pam
    ];
    runtimeTools = with pkgs; [
      wireplumber
      pipewire
      brightnessctl
      wtype
      systemd
      curl
      wl-clipboard
      dconf
      wlsunset
    ];

    # Cargo resolves ATK crates relative to the ashell checkout via ../atk.
    combinedSrc = pkgs.runCommand "ashell-workspace-src" { } ''
      mkdir -p "$out"
      cp -r ${inputs.ashell} "$out/ashell"
      cp -r ${inputs.atk} "$out/atk"
    '';
  in {
    packages.ashell = pkgs.rustPlatform.buildRustPackage {
      pname = "ashell";
      version = "0.1.0";
      src = combinedSrc;
      sourceRoot = "${combinedSrc.name}/ashell";

      postUnpack = ''
        chmod -R u+w .
      '';

      cargoLock.lockFile = builtins.path { path = "${inputs.ashell}/Cargo.lock"; };
      cargoBuildFlags = [
        "-p"
        "ashell"
        "--bin"
        "ashell"
      ];
      cargoTestFlags = [ "--workspace" ];

      nativeBuildInputs = with pkgs; [
        pkg-config
        makeBinaryWrapper
        clang
      ];

      buildInputs = runtimeLibs ++ [ pkgs.noto-fonts ];

      SKIA_BINARIES_URL = "file://${atkBuild.skiaBinaries}";
      LIBCLANG_PATH = "${pkgs.llvmPackages.libclang.lib}/lib";
      ATK_LATIN_FONT = "${pkgs.noto-fonts}/share/fonts/noto/NotoSans.ttf";
      ATK_ARABIC_FONT = "${pkgs.noto-fonts}/share/fonts/noto/NotoSansArabic.ttf";

      doCheck = true;

      postInstall = ''
        wrapProgram "$out/bin/ashell" \
          --set-default ATK_LATIN_FONT "${pkgs.noto-fonts}/share/fonts/noto/NotoSans.ttf" \
          --set-default ATK_ARABIC_FONT "${pkgs.noto-fonts}/share/fonts/noto/NotoSansArabic.ttf" \
          --suffix LD_LIBRARY_PATH : "${lib.makeLibraryPath runtimeLibs}" \
          --suffix PATH : "${lib.makeBinPath runtimeTools}"

        install -Dm644 assets/icon.svg "$out/share/icons/hicolor/scalable/apps/ashell.svg"
        mkdir -p "$out/lib/systemd/user"

        cat > "$out/lib/systemd/user/ashell.service" <<EOF
        [Unit]
        Description=ashell Wayland desktop shell
        PartOf=graphical-session.target
        After=graphical-session.target

        [Service]
        Type=simple
        ExecStart=$out/bin/ashell
        Restart=on-failure

        [Install]
        WantedBy=graphical-session.target
        EOF

        cat > "$out/lib/systemd/user/ashell-mobile.service" <<EOF
        [Unit]
        Description=ashell Wayland mobile shell
        PartOf=graphical-session.target
        After=graphical-session.target

        [Service]
        Type=simple
        Environment=UNISHELL_FORM=mobile
        ExecStart=$out/bin/ashell --mobile
        Restart=on-failure

        [Install]
        WantedBy=graphical-session.target
        EOF
      '';

      meta = with lib; {
        description = "Fast, lightweight Wayland desktop & mobile shell powered by atk";
        license = with licenses; [
          mit
          asl20
        ];
        mainProgram = "ashell";
        platforms = config.systems;
      };
    };
  };
}
