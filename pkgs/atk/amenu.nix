{ config, ... }: {
  perSystem = { lib, atkBuild, ... }: let
    inherit (atkBuild) runtimeLibs fontEnv;
    wrapAmenu = path: ''
      wrapProgram "${path}" \
        --inherit-argv0 \
        --set-default ATK_LATIN_FONT "${fontEnv.ATK_LATIN_FONT}" \
        --set-default ATK_ARABIC_FONT "${fontEnv.ATK_ARABIC_FONT}" \
        --set-default ATK_EMOJI_FONT "${fontEnv.ATK_EMOJI_FONT}" \
        --suffix LD_LIBRARY_PATH : "${lib.makeLibraryPath runtimeLibs}"
    '';
    # One amenu-based program (or set of programs) from the workspace.
    mkAmenu =
      {
        pname,
        crate,
        bins,
        description,
        mainProgram ? builtins.head bins,
        postInstall ? "",
      }:
      atkBuild.mkPackage (fontEnv // {
        inherit pname;
        cargoBuildFlags = [ "-p" crate ] ++ lib.concatMap (bin: [ "--bin" bin ]) bins;
        cargoTestFlags = [ "-p" crate ];
        buildInputs = runtimeLibs;

        postInstall =
          lib.concatMapStrings (b: wrapAmenu "$out/bin/${b}") (
            builtins.filter (b: b != "amenu-portal") bins
          )
          + postInstall;

        meta = with lib; {
          inherit description mainProgram;
          license = with licenses; [
            mit
            asl20
          ];
          platforms = config.systems;
        };
      });
  in {
    # Standalone amenu: installable without the atk shell or the multi-call binary.
    # `amenu.override { dmenuCompat = true; }` also installs `dmenu` and `dmenu_run` symlinks.
    packages.amenu = lib.makeOverridable (
      {
        dmenuCompat ? false,
      }:
      mkAmenu {
        pname = "amenu";
        crate = "amenu";
        bins = [
          "amenu"
          "amenu-run"
          "amenu-app-run"
          "amenu-pinentry"
        ];
        description = "dmenu-compatible menu for Wayland, built on atk";
        postInstall = lib.optionalString dmenuCompat ''
          ln -s amenu "$out/bin/dmenu"
          ln -s amenu-run "$out/bin/dmenu_run"
        '';
      }
    ) { };

    # gpg-agent pinentry on amenu. `bin/pinentry` too, for modules that expect that name
    # (NixOS `programs.gnupg.agent.pinentryPackage`, home-manager `pinentry.package`).
    packages.amenu-pinentry = mkAmenu {
      pname = "amenu-pinentry";
      crate = "amenu";
      bins = [ "amenu-pinentry" ];
      description = "pinentry for gpg-agent that asks with amenu";
      postInstall = ''
        ln -s amenu-pinentry "$out/bin/pinentry"
      '';
    };

    # xdg-desktop-portal backend: add to NixOS `xdg.portal.extraPortals` (installs the
    # .portal file, the D-Bus activation file and the systemd user unit), then pick it in
    # `xdg.portal.config.<desktop>` (see share/doc/amenu-portal/portals.conf).
    packages.amenu-portal = mkAmenu {
      pname = "amenu-portal";
      crate = "amenu-portal";
      bins = [ "amenu-portal" ];
      description = "xdg-desktop-portal backend (file/app chooser, access dialogs) on amenu";
      postInstall = ''
        mkdir -p "$out/libexec"
        mv "$out/bin/amenu-portal" "$out/libexec/amenu-portal"
        rmdir "$out/bin"
        ${wrapAmenu "$out/libexec/amenu-portal"}
        data=crates/amenu-portal/data
        install -Dm644 $data/amenu.portal "$out/share/xdg-desktop-portal/portals/amenu.portal"
        install -Dm644 $data/org.freedesktop.impl.portal.desktop.amenu.service \
          "$out/share/dbus-1/services/org.freedesktop.impl.portal.desktop.amenu.service"
        install -Dm644 $data/amenu-portal.service "$out/lib/systemd/user/amenu-portal.service"
        install -Dm644 $data/amenu-portals.conf "$out/share/doc/amenu-portal/portals.conf"
        substituteInPlace \
          "$out/share/dbus-1/services/org.freedesktop.impl.portal.desktop.amenu.service" \
          "$out/lib/systemd/user/amenu-portal.service" \
          --replace-fail "@libexec@" "$out/libexec"
      '';
    };
  };
}
