{ inputs, ... }: {
  perSystem = { pkgs, system, ... }: let
    skiaMeta = {
      x86_64-linux = {
        target = "x86_64-unknown-linux-gnu";
        hash = "sha256-FBvGMlj5xAJZ6h8QGvpygifMoOzIULXFbYwLGcyQ7hs=";
      };
      aarch64-linux = {
        target = "aarch64-unknown-linux-gnu";
        hash = "sha256-Kon6K/vpEbS0/9Y1tlCw/kwpWtAJfGSec2+IPVZV2yk=";
      };
    };
    skiaInfo = skiaMeta.${system};
    skiaBinaries = pkgs.fetchurl {
      url = "https://github.com/rust-skia/skia-binaries/releases/download/0.158.0/skia-binaries-92f4495fa0fd94959e3b-${skiaInfo.target}-ganesh-gl-jpegd-jpege-pdf.tar.gz";
      inherit (skiaInfo) hash;
    };
    # No `mesa`: libglvnd loads the GPU driver from /run/opengl-driver (mesa alone is
    # ~820 MiB of closure with LLVM).
    runtimeLibs = with pkgs; [
      wayland
      libxkbcommon
      libglvnd
      fontconfig
      freetype
      expat
      zlib
      bzip2
      libpng
      brotli
      linux-pam
    ];

    # Wayland-only libxkbcommon for standalone viewer closures: drops xkeyboard-config (~10.5 MiB),
    # libxml2 (~1.5 MiB), libxcb, and libx11.
    libxkbcommonSlim = pkgs.libxkbcommon.overrideAttrs (_old: {
      pname = "libxkbcommon-slim";
      outputs = [
        "out"
        "dev"
      ];
      nativeBuildInputs = with pkgs; [
        meson
        ninja
        pkg-config
        bison
      ];
      buildInputs = with pkgs; [
        wayland
        wayland-protocols
      ];
      mesonFlags = [
        "-Denable-x11=false"
        "-Denable-xkbregistry=false"
        "-Denable-tools=false"
        "-Denable-wayland=false"
        "-Denable-docs=false"
        "-Denable-bash-completion=false"
        "-Dxkb-config-root=/etc/X11/xkb"
        "-Dxkb-config-versioned-extensions-path=/etc/X11/xkb.d"
        "-Dxkb-config-unversioned-extensions-path=/etc/X11/xkb.d"
        "-Dx-locale-root=/run/current-system/sw/share/X11/locale"
      ];
      doCheck = false;
    });

    # EGL/GLESv2-only libglvnd: drops X11, GLX, GLES1, and libxcb/libX11/libXext runtime deps.
    libglvndSlim = pkgs.libglvnd.overrideAttrs (old: {
      pname = "libglvnd-slim";
      buildInputs = [ ];
      configureFlags = (old.configureFlags or [ ]) ++ [
        "--disable-x11"
        "--disable-glx"
        "--disable-gles1"
      ];
      postFixup = "";
    });

    # The viewer needs no PAM (only the shell's lock screen does) and uses Wayland-only slim
    # libxkbcommon + libglvnd without X11/GLX/xkeyboard-config.
    viewerLibs = map (
      p:
      if p == pkgs.libxkbcommon then
        libxkbcommonSlim
      else if p == pkgs.libglvnd then
        libglvndSlim
      else
        p
    ) (builtins.filter (p: p != pkgs.linux-pam) runtimeLibs);

    # libjpeg-turbo linked statically (aview's JPEG decoder, MuPDF's DCT): +1.2 MB of binary
    # instead of 2.3 MiB of closure.
    jpegStatic = pkgs.libjpeg_turbo.override {
      enableStatic = true;
      enableShared = false;
    };
    jpegEnv = {
      TURBOJPEG_STATIC = "1";
      TURBOJPEG_LIB_DIR = "${jpegStatic.out}/lib";
      TURBOJPEG_INCLUDE_DIR = "${jpegStatic.dev}/include";
    };

    # Only the three font files atk loads, not all of noto-fonts (~50 MiB).
    atkFonts = pkgs.runCommand "atk-fonts" { } ''
      install -Dm444 ${pkgs.noto-fonts}/share/fonts/noto/NotoSans.ttf \
        "$out/share/fonts/atk/NotoSans.ttf"
      install -Dm444 ${pkgs.noto-fonts}/share/fonts/noto/NotoSansArabic.ttf \
        "$out/share/fonts/atk/NotoSansArabic.ttf"
      install -Dm444 ${pkgs.noto-fonts-color-emoji}/share/fonts/noto/NotoColorEmoji.ttf \
        "$out/share/fonts/atk/NotoColorEmoji.ttf"
    '';
    fontEnv = {
      ATK_LATIN_FONT = "${atkFonts}/share/fonts/atk/NotoSans.ttf";
      ATK_ARABIC_FONT = "${atkFonts}/share/fonts/atk/NotoSansArabic.ttf";
      ATK_EMOJI_FONT = "${atkFonts}/share/fonts/atk/NotoColorEmoji.ttf";
    };

    # Standalone viewer drops the ~10 MiB color emoji font.
    aviewFonts = pkgs.runCommand "aview-fonts" { } ''
      install -Dm444 ${pkgs.noto-fonts}/share/fonts/noto/NotoSans.ttf \
        "$out/share/fonts/atk/NotoSans.ttf"
      install -Dm444 ${pkgs.noto-fonts}/share/fonts/noto/NotoSansArabic.ttf \
        "$out/share/fonts/atk/NotoSansArabic.ttf"
    '';
    aviewFontEnv = {
      ATK_LATIN_FONT = "${aviewFonts}/share/fonts/atk/NotoSans.ttf";
      ATK_ARABIC_FONT = "${aviewFonts}/share/fonts/atk/NotoSansArabic.ttf";
    };
  in {
    # All ATK crates share a workspace, Cargo.lock and Skia binary.
    _module.args.atkBuild = {
      inherit skiaBinaries runtimeLibs viewerLibs fontEnv aviewFontEnv jpegEnv jpegStatic;

      mkPackage = args: pkgs.rustPlatform.buildRustPackage ({
        version = "0.1.0";
        src = inputs.atk;
        cargoLock.lockFile = builtins.path { path = "${inputs.atk}/Cargo.lock"; };
        nativeBuildInputs = with pkgs; [ pkg-config makeBinaryWrapper clang ];
        SKIA_BINARIES_URL = "file://${skiaBinaries}";
        LIBCLANG_PATH = "${pkgs.llvmPackages.libclang.lib}/lib";
      } // args);
    };
  };
}
