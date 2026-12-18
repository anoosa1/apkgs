{ self, ... }: {
  flake.nixosModules.atk-greeter = { config, lib, pkgs, ... }:
    let
      inherit (lib)
        literalExpression
        mkDefault
        mkEnableOption
        mkIf
        mkOption
        types
        ;
      cfg = config.services.displayManager.atk-greeter;
      cfgAutoLogin = config.services.displayManager.autoLogin;
      sessionData = config.services.displayManager.sessionData;
      tomlFormat = pkgs.formats.toml { };
      compName = cfg.compositor.name;

      # A path literal is copied to the store; strings (store or runtime paths) are kept.
      toPathString = p: if builtins.isPath p then "${p}" else toString p;
      inStore = p: lib.hasPrefix "${builtins.storeDir}/" p;

      compositorPkg =
        if cfg.compositor.package != null then
          cfg.compositor.package
        else if compName == "cage" then
          pkgs.cage
        else if compName == "custom" then
          null
        else
          lib.attrByPath [ "programs" compName "package" ] null config;
      # Falls back to a bare name (resolved through PATH) so evaluation reaches the assertions.
      compBin = bin: if compositorPkg == null then bin else lib.getExe' compositorPkg bin;

      # Runtime wallpapers (e.g. under /home) are copied into the state dir before greetd
      # starts, so the unprivileged greeter user can read them.
      wallpaperSrc = if cfg.wallpaper == null then null else toPathString cfg.wallpaper;
      stageWallpaper = wallpaperSrc != null && !(inStore wallpaperSrc);
      wallpaperPath = if stageWallpaper then "${cfg.stateDir}/wallpaper" else wallpaperSrc;
      stageWallpaperScript = lib.optionalString stageWallpaper ''
        src=${lib.escapeShellArg wallpaperSrc}
        dest=${lib.escapeShellArg "${cfg.stateDir}/wallpaper"}
        if [ -f "$src" ]; then
          ${pkgs.coreutils}/bin/install -d -m 0750 \
            -o ${lib.escapeShellArg cfg.user} -g ${lib.escapeShellArg cfg.group} \
            ${lib.escapeShellArg cfg.stateDir}
          ${pkgs.coreutils}/bin/install -m 0640 \
            -o ${lib.escapeShellArg cfg.user} -g ${lib.escapeShellArg cfg.group} \
            "$src" "$dest.tmp"
          ${pkgs.coreutils}/bin/mv -f "$dest.tmp" "$dest"
        fi
      '';

      themePath =
        if cfg.themeFile != null then
          toPathString cfg.themeFile
        else if cfg.themeSettings != { } then
          "${tomlFormat.generate "atk-greeter-theme.toml" cfg.themeSettings}"
        else
          null;

      systemSessionDirs = [
        "${sessionData.desktops}/share/wayland-sessions"
        "${sessionData.desktops}/share/xsessions"
      ];
      # `bash -lc 'exec "$@"' -- <session argv>`: sessions start with the user's login profile.
      loginShellWrapper = [
        (lib.getExe pkgs.bash)
        "-lc"
        ''exec "$@"''
        "--"
      ];
      settings = lib.recursiveUpdate (
        {
          state_dir = cfg.stateDir;
          session_dirs = cfg.sessionDirs ++ systemSessionDirs;
        }
        // lib.optionalAttrs (themePath != null) { theme_path = themePath; }
        // lib.optionalAttrs (wallpaperPath != null) { wallpaper = wallpaperPath; }
        // lib.optionalAttrs cfg.useLoginShellWrapper { session_wrapper = loginShellWrapper; }
      ) cfg.settings;
      configFile = tomlFormat.generate "atk-greeter-config.toml" settings;

      greeterCmd = lib.escapeShellArgs [
        (lib.getExe cfg.package)
        "--config"
        "${configFile}"
      ];
      # Runs the greeter, then asks the compositor to exit so greetd can start the session.
      mkRunner =
        name: quitCmd:
        pkgs.writeShellScript "atk-greeter-run-${name}" ''
          ${greeterCmd}
          status=$?
          ${quitCmd} || true
          exit "$status"
        '';

      niriConf = pkgs.writeText "atk-greeter-niri.kdl" ''
        hotkey-overlay {
            skip-at-startup
        }
        ${cfg.compositor.customConfig}
      '';
      swayConf = pkgs.writeText "atk-greeter-sway.conf" ''
        exec "${mkRunner "sway" "${compBin "swaymsg"} exit"}"
        ${cfg.compositor.customConfig}
      '';
      hyprConf = pkgs.writeText "atk-greeter-hyprland.conf" ''
        misc {
            disable_hyprland_logo = true
            disable_splash_rendering = true
        }
        exec-once = ${mkRunner "hyprland" "${compBin "hyprctl"} dispatch exit"}
        ${cfg.compositor.customConfig}
      '';

      launch =
        {
          niri = "exec ${compBin "niri"} -c ${niriConf} -- ${
            mkRunner "niri" "${compBin "niri"} msg action quit --skip-confirmation"
          }";
          awm = "exec ${compBin "awm"} -s ${mkRunner "awm" "${compBin "awm"} msg quit"}";
          cage = "exec ${compBin "cage"} -s -- ${greeterCmd} --toplevel";
          sway = "exec ${compBin "sway"} --config ${swayConf}";
          hyprland = "exec ${compBin "Hyprland"} --config ${hyprConf}";
          custom = "exec ${toString cfg.compositor.command}";
        }
        .${compName};

      exportVar = name: value: "export ${name}=${lib.escapeShellArg value}";
      greeterStart = pkgs.writeShellScriptBin "atk-greeter-start" ''
        export PATH=${
          lib.makeBinPath (
            builtins.filter (p: p != null) [
              cfg.package
              compositorPkg
              config.systemd.package
              pkgs.coreutils
              pkgs.bash
            ]
          )
        }''${PATH:+:$PATH}
        ${exportVar "ATK_GREETER_CONFIG" "${configFile}"}
        ${exportVar "ATK_GREETER_SESSION_DIRS" (lib.concatStringsSep ":" systemSessionDirs)}
        ${lib.optionalString (cfg.fontFile != null) (
          exportVar "ATK_LATIN_FONT" (toPathString cfg.fontFile)
        )}
        ${lib.optionalString (cfg.arabicFontFile != null) (
          exportVar "ATK_ARABIC_FONT" (toPathString cfg.arabicFontFile)
        )}
        ${lib.concatStringsSep "\n" (lib.mapAttrsToList exportVar cfg.extraEnv)}
        ${launch}${lib.optionalString cfg.logs.save " >${lib.escapeShellArg cfg.logs.path} 2>&1"}
      '';

      # Same resolution as nixpkgs' dux-greeter: the autologin session's `Exec=`.
      autoLoginCommand =
        pkgs.runCommand "atk-greeter-autologin-command"
          {
            nativeBuildInputs = [
              pkgs.gnugrep
              pkgs.coreutils
            ];
          }
          ''
            set -euo pipefail
            session="${toString sessionData.autologinSession}"
            desktops="${sessionData.desktops}"
            for sessionFile in \
              "$desktops/share/wayland-sessions/$session.desktop" \
              "$desktops/share/xsessions/$session.desktop"
            do
              if [ -f "$sessionFile" ]; then
                command="$(grep -m1 '^Exec=' "$sessionFile" | cut -d= -f2- || true)"
                if [ -n "$command" ]; then
                  printf '%s\n' "$command" > "$out"
                  exit 0
                fi
              fi
            done
            echo "atk-greeter autologin: could not resolve Exec for session '$session'" >&2
            exit 1
          '';
    in
    {
      options.services.displayManager.atk-greeter = {
        enable = mkEnableOption "atk-greeter Wayland greeter for greetd";

        package = mkOption {
          type = types.package;
          default = self.packages.${pkgs.stdenv.hostPlatform.system}.atk-greeter;
          defaultText = literalExpression "apkgs.packages.\${pkgs.stdenv.hostPlatform.system}.atk-greeter";
          description = "The atk-greeter package.";
        };

        user = mkOption {
          type = types.str;
          default = "atk-greeter";
          description = "User the greeter runs as. Created only when left at the default.";
        };

        group = mkOption {
          type = types.str;
          default = "atk-greeter";
          description = "Group of the greeter user. Created only when left at the default.";
        };

        stateDir = mkOption {
          type = types.str;
          default = "/var/lib/atk-greeter";
          description = ''
            Remembered user/session, greeter-managed avatars (`avatars/<user>`) and the staged
            wallpaper. Written to `state_dir` in the config.
          '';
        };

        compositor = {
          name = mkOption {
            type = types.enum [
              "niri"
              "awm"
              "cage"
              "sway"
              "hyprland"
              "custom"
            ];
            default = "niri";
            description = ''
              Compositor the greeter runs in. `cage` runs it as a regular toplevel window;
              the others use layer-shell. `custom` runs {option}`compositor.command`.
            '';
          };

          package = mkOption {
            type = types.nullOr types.package;
            default = null;
            description = ''
              Compositor package. `null` uses `programs.<name>.package` (niri, awm, sway,
              hyprland) or `pkgs.cage`.
            '';
          };

          customConfig = mkOption {
            type = types.lines;
            default = "";
            description = ''
              Appended to the generated compositor config (niri, sway, hyprland). Ignored by
              awm, cage and custom.
            '';
          };

          command = mkOption {
            type = types.nullOr types.str;
            default = null;
            example = "cage -s -- atk-greeter --toplevel";
            description = ''
              Shell command for `compositor.name = "custom"`. It must start `atk-greeter`
              (on `PATH`; `$ATK_GREETER_CONFIG` names the generated config) and exit once the
              greeter does.
            '';
          };
        };

        themeFile = mkOption {
          type = types.nullOr types.path;
          default = null;
          description = "atk `theme.toml` for the greeter. Takes precedence over `themeSettings`.";
        };

        themeSettings = mkOption {
          type = tomlFormat.type;
          default = { };
          example = literalExpression ''
            {
              scheme = "dark";
              frost = 0;
              palette.accent = "#89b4fa";
              spacing.radius = 0.0;
            }
          '';
          description = "atk `theme.toml` contents, used when `themeFile` is null.";
        };

        settings = mkOption {
          type = tomlFormat.type;
          default = { };
          example = literalExpression ''
            {
              show_seconds = true;
              wallpaper_fit = "cover";
              default_session = "niri";
            }
          '';
          description = ''
            atk-greeter `config.toml` keys. Merged over the generated `state_dir`,
            `session_dirs`, `theme_path`, `wallpaper` and `session_wrapper` (these win when
            set here).
          '';
        };

        wallpaper = mkOption {
          type = types.nullOr (types.either types.path types.str);
          default = null;
          example = "/home/alice/pics/wall.jpg";
          description = ''
            Wallpaper (PNG or JPEG). Store paths are used directly; other paths are copied to
            `''${stateDir}/wallpaper` when greetd starts (the last copy is kept if the file is
            missing then).
          '';
        };

        fontFile = mkOption {
          type = types.nullOr (types.either types.path types.str);
          default = null;
          description = "Latin font file (`ATK_LATIN_FONT`). Null keeps the package default.";
        };

        arabicFontFile = mkOption {
          type = types.nullOr (types.either types.path types.str);
          default = null;
          description = "Arabic font file (`ATK_ARABIC_FONT`). Null keeps the package default.";
        };

        sessionDirs = mkOption {
          type = types.listOf types.str;
          default = [ ];
          description = ''
            Extra session directories, searched before the NixOS session packages
            (`services.displayManager.sessionData.desktops`).
          '';
        };

        useLoginShellWrapper = mkOption {
          type = types.bool;
          default = true;
          description = ''
            Start sessions through `bash -lc 'exec "$@"' --` so the user's login profile is
            sourced. Ignored when `settings.session_wrapper` is set.
          '';
        };

        extraEnv = mkOption {
          type = types.attrsOf types.str;
          default = { };
          example = {
            XKB_DEFAULT_LAYOUT = "us,ara";
          };
          description = "Extra environment for the compositor and greeter.";
        };

        logs = {
          save = mkEnableOption "saving compositor and greeter output to a file";
          path = mkOption {
            type = types.str;
            default = "/tmp/atk-greeter.log";
            description = "Log file used when `logs.save` is enabled.";
          };
        };
      };

      config = mkIf cfg.enable {
        assertions = [
          {
            assertion = compName == "custom" -> cfg.compositor.command != null;
            message = ''
              atk-greeter: compositor.name = "custom" needs
              services.displayManager.atk-greeter.compositor.command.
            '';
          }
          {
            assertion = compName != "custom" -> compositorPkg != null;
            message = ''
              atk-greeter: no package found for compositor "${compName}". Enable it with
                programs.${compName}.enable = true;
              or set services.displayManager.atk-greeter.compositor.package.
            '';
          }
          {
            assertion = cfgAutoLogin.enable -> sessionData.autologinSession != null;
            message = ''
              atk-greeter auto-login requires services.displayManager.defaultSession to be set,
              or at least one session in services.displayManager.sessionPackages.
            '';
          }
        ];

        services.greetd = {
          enable = mkDefault true;
          settings = {
            default_session = {
              inherit (cfg) user;
              command = lib.getExe greeterStart;
            };
            initial_session = mkIf (cfgAutoLogin.enable && cfgAutoLogin.user != null) {
              inherit (cfgAutoLogin) user;
              command = ''${lib.getExe pkgs.bash} -lc "${config.systemd.package}/bin/systemd-cat $(<${autoLoginCommand})"'';
            };
          };
        };

        # Default config path, so `atk-greeter --demo --toplevel` matches the real greeter.
        environment.etc."atk-greeter/config.toml".source = configFile;
        environment.systemPackages = [ cfg.package ];

        users.users = mkIf (cfg.user == "atk-greeter") {
          atk-greeter = {
            description = "atk-greeter user";
            isSystemUser = true;
            inherit (cfg) group;
            home = cfg.stateDir;
            homeMode = "0750";
            createHome = true;
            extraGroups = [ "video" ];
          };
        };
        users.groups = mkIf (cfg.group == "atk-greeter") { atk-greeter = { }; };

        systemd.tmpfiles.settings."10-atk-greeter" = {
          ${cfg.stateDir}.d = {
            inherit (cfg) user group;
            mode = "0750";
          };
          "${cfg.stateDir}/avatars".d = {
            inherit (cfg) user group;
            mode = "0755";
          };
        };

        systemd.services.greetd.preStart = mkIf stageWallpaper stageWallpaperScript;
        system.activationScripts.atk-greeter-wallpaper = mkIf stageWallpaper {
          deps = [ "users" ];
          text = stageWallpaperScript;
        };

        security.pam.services.${cfg.user} = { };

        hardware.graphics.enable = mkDefault true;
        services.libinput.enable = mkDefault true;
      };
    };
}
