{ config, ... }: {
  perSystem = { pkgs, lib, atkBuild, self', ... }: let
    inherit (atkBuild) viewerLibs aviewFontEnv jpegStatic jpegEnv;
    # Decode-only libheif for aview's `heif` feature: AVIF through dav1d, HEIC through
    # libde265. Stock nixpkgs libheif also links x265, libaom, rav1e and gdk-pixbuf
    # (~70 MiB of closure); this one adds 5.4 MiB (libheif 1.9, dav1d 2.5, libde265 1.0).
    libheifSlim = pkgs.libheif.overrideAttrs (old: {
      pname = "libheif-slim";
      outputs = [
        "out"
        "dev"
      ];
      buildInputs = with pkgs; [
        dav1d
        libde265
      ];
      cmakeBuildType = "MinSizeRel";
      cmakeFlags = (old.cmakeFlags or [ ]) ++ [
        "-DWITH_DAV1D=ON"
        "-DWITH_LIBDE265=ON"
        "-DWITH_HEADER_COMPRESSION=OFF"
        "-DWITH_EXAMPLES=OFF"
        "-DWITH_GDK_PIXBUF=OFF"
        "-DWITH_AOM_DECODER=OFF"
        "-DWITH_AOM_ENCODER=OFF"
        "-DWITH_X265=OFF"
        "-DWITH_RAV1E=OFF"
        "-DWITH_SvtEnc=OFF"
        "-DWITH_JPEG_DECODER=OFF"
        "-DWITH_JPEG_ENCODER=OFF"
        "-DWITH_OpenJPEG_DECODER=OFF"
        "-DWITH_OpenJPEG_ENCODER=OFF"
        "-DWITH_UNCOMPRESSED_CODEC=OFF"
        "-DENABLE_PLUGIN_LOADING=OFF"
        "-DBUILD_TESTING=OFF"
      ];
      env = { };
      postInstall = "";
      postFixup = "";
    });

    docMime = [
      "image/jp2"
      "application/pdf"
      "application/oxps"
      "application/vnd.ms-xpsdocument"
      "application/epub+zip"
      "application/x-mobipocket-ebook"
      "application/x-fictionbook+xml"
      "application/vnd.comicbook+zip"
      "application/x-cbz"
    ];
    mkAview =
      {
        pname,
        features,
        documents,
        description,
        license,
        # MuPDF links system zlib/freetype/libjpeg; standalone image viewer links turbojpeg statically.
        staticJpeg,
      }:
      atkBuild.mkPackage (
        aviewFontEnv
        // lib.optionalAttrs staticJpeg jpegEnv
        // {
          inherit pname;
          cargoBuildFlags = [
            "-p"
            "aview"
            "--bin"
            "aview"
            "--features"
            (builtins.concatStringsSep "," features)
          ];
          # Tested in the workspace (and by the atk package); the MuPDF build would run
          # twice.
          doCheck = false;
          buildInputs = viewerLibs ++ [
            (if staticJpeg then jpegStatic else pkgs.libjpeg_turbo)
            libheifSlim
          ];

          postInstall = ''
            strip --strip-all "$out/bin/aview"
            wrapProgram "$out/bin/aview" \
              --set-default ATK_LATIN_FONT "${aviewFontEnv.ATK_LATIN_FONT}" \
              --set-default ATK_ARABIC_FONT "${aviewFontEnv.ATK_ARABIC_FONT}" \
              --suffix LD_LIBRARY_PATH : "${lib.makeLibraryPath viewerLibs}"
            data=crates/aview/data
            install -Dm644 $data/aview.1 "$out/share/man/man1/aview.1"
            install -Dm644 $data/aview.desktop "$out/share/applications/aview.desktop"
            install -Dm755 crates/aview/tests/nsxiv-examples/key-handler \
              "$out/share/doc/aview/examples/key-handler"
            for s in image-info thumb-info win-title; do
              install -Dm755 crates/aview/tests/nsxiv-examples/$s "$out/share/doc/aview/examples/$s"
            done
          ''
          + lib.optionalString (!documents) ''
            # Images only: drop the document types, and say so.
            sed -i \
              -e 's#^GenericName=.*#GenericName=Image Viewer#' \
              -e 's#^Comment=.*#Comment=View images; nsxiv-compatible#' \
              -e 's#^Keywords=.*#Keywords=image;picture;photo;viewer;nsxiv;#' \
              ${lib.concatMapStrings (m: "-e 's#${m};##' ") docMime} \
              "$out/share/applications/aview.desktop"
          '';

          meta = {
            inherit description license;
            mainProgram = "aview";
            platforms = config.systems;
          };
        }
      );
  in {
    # MuPDF adds document support and makes the full viewer AGPL-3.0.
    packages.aview-unwrapped = mkAview {
      pname = "aview";
      features = [
        "pdf"
        "build-sources"
        "jxl"
        "heif"
        "ps"
        "imlib2-fallback"
      ];
      documents = true;
      description = "Image and document viewer for Wayland (nsxiv-compatible, PDF/EPUB/XPS/CBZ, LaTeX/Typst)";
      license = lib.licenses.agpl3Plus;
      staticJpeg = false;
    };

    packages.aview-image = mkAview {
      pname = "aview-image";
      features = [
        "jxl"
        "heif"
        "ps"
        "imlib2-fallback"
      ];
      documents = false;
      description = "nsxiv-compatible image viewer for Wayland (aview without documents)";
      license = lib.licenses.gpl3Plus;
      staticJpeg = true;
    };

    # Add Ghostscript and imlib2 separately to keep the minimal viewer available.
    packages.aview = pkgs.symlinkJoin {
      name = "aview";
      paths = [ self'.packages.aview-unwrapped ];
      nativeBuildInputs = [ pkgs.makeWrapper ];

      postBuild = ''
        wrapProgram $out/bin/aview \
          --suffix PATH : "${lib.makeBinPath [ pkgs.ghostscript_headless ]}" \
          --set-default AVIEW_IMLIB2 "${lib.getLib pkgs.imlib2}/lib/libImlib2.so.1"
      '';

      meta = {
        inherit (self'.packages.aview-unwrapped.meta) mainProgram description license platforms;
      };
    };
  };
}
