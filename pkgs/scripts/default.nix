{ inputs, ... }: {
  perSystem = { pkgs, lib, self', ... }: let
    mkScript = pname: description: runtimeInputs:
      pkgs.stdenvNoCC.mkDerivation {
        inherit pname;
        version = "1.0";
        src = inputs.scripts;
        dontUnpack = true;
        nativeBuildInputs = [ pkgs.makeWrapper ];

        installPhase = ''
          runHook preInstall
          install -Dm755 "$src/${pname}.sh" "$out/bin/${pname}.sh"
          substituteInPlace "$out/bin/${pname}.sh" \
            --replace-fail "#!/bin/sh" "#!${pkgs.runtimeShell}"
          wrapProgram "$out/bin/${pname}.sh" \
            --prefix PATH : "${lib.makeBinPath runtimeInputs}"
          runHook postInstall
        '';

        meta = {
          inherit description;
          homepage = "https://github.com/anoosa1/scripts";
          mainProgram = "${pname}.sh";
          license = lib.licenses.gpl3Only;
          platforms = lib.platforms.linux;
        };
      };
  in {
    packages = {
      bookmarks = mkScript "bookmarks" "Bookmark links with bemenu" (with pkgs; [
        coreutils gnugrep gnused libnotify wl-clipboard bemenu wtype
      ]);

      bwmenu = mkScript "bwmenu" "Copy or autofill Bitwarden logins with bemenu" (with pkgs; [
        coreutils gawk rbw jq bemenu libnotify wl-clipboard wtype
      ]);

      bwmenu-pinentry = mkScript "bwmenu-pinentry" "Read the rbw master password from pass" [
        pkgs.coreutils pkgs.pass self'.packages.amenu
      ];

      define = mkScript "define" "Look up word definitions" (with pkgs; [
        libnotify wl-clipboard jq curl
      ]);

      handler = mkScript "handler" "Open or queue downloads" (with pkgs; [
        coreutils util-linux bemenu yt-dlp libnotify wl-clipboard curlMinimal mpv imv elinks zathura ts
      ]);
    };
  };
}
