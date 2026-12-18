{ self, ... }: {
  flake.homeModules.ashell = { config, lib, pkgs, ... }:
    let
      cfg = config.programs.ashell;
      tomlFormat = pkgs.formats.toml { };
      extraThemeSettings = lib.filterAttrs (_: v: v != null) {
        font_path = if cfg.fontFile != null then toString cfg.fontFile else null;
        arabic_font_path =
          if cfg.arabicFontFile != null then toString cfg.arabicFontFile else null;
      };
      mergedSettings =
        if extraThemeSettings == { } then
          cfg.settings
        else
          lib.recursiveUpdate cfg.settings { theme = extraThemeSettings; };
      configFile = tomlFormat.generate "ashell-config.toml" mergedSettings;
      formFlag =
        if cfg.formFactor == "desktop" then
          " --desktop"
        else if cfg.formFactor == "mobile" then
          " --mobile"
        else
          "";
    in
    {
      disabledModules = [ "programs/ashell.nix" ];

      options.programs.ashell = {
        enable = lib.mkEnableOption "ashell Wayland desktop & mobile shell";
        package = lib.mkOption {
          type = lib.types.package;
          default = self.packages.${pkgs.stdenv.hostPlatform.system}.ashell;
          description = "The ashell package to install.";
        };
        formFactor = lib.mkOption {
          type = lib.types.enum [
            "auto"
            "desktop"
            "mobile"
          ];
          default = "auto";
          description = "Default form factor flag passed to ashell.";
        };
        fontFile = lib.mkOption {
          type = lib.types.nullOr lib.types.path;
          default = null;
          description = "Optional custom primary font file merged into settings.theme.font_path.";
        };
        arabicFontFile = lib.mkOption {
          type = lib.types.nullOr lib.types.path;
          default = null;
          description = "Optional custom Arabic font file merged into settings.theme.arabic_font_path.";
        };
        settings = lib.mkOption {
          inherit (tomlFormat) type;
          default = { };
          description = "Declarative configuration serialized to $XDG_CONFIG_HOME/ashell/config.toml.";
        };
        systemd = {
          enable = lib.mkEnableOption "ashell systemd user service";
          restartIfChanged = lib.mkOption {
            type = lib.types.bool;
            default = true;
          };
          target = lib.mkOption {
            type = lib.types.str;
            default = "graphical-session.target";
          };
        };
      };

      config = lib.mkIf cfg.enable {
        home.packages = [ cfg.package ];

        xdg.configFile."ashell/config.toml" = lib.mkIf (mergedSettings != { }) {
          source = configFile;
        };

        systemd.user.services.ashell = lib.mkIf cfg.systemd.enable {
          Unit = {
            Description = "ashell Wayland desktop & mobile shell";
            PartOf = [ cfg.systemd.target ];
            After = [ cfg.systemd.target ];
            X-Restart-Triggers =
              lib.mkIf (cfg.systemd.restartIfChanged && mergedSettings != { }) [ configFile ];
          };
          Service = {
            Type = "simple";
            ExecStart = "${lib.getExe cfg.package}${formFlag}";
            Restart = "on-failure";
            RestartSec = 1;
          };
          Install = {
            WantedBy = [ cfg.systemd.target ];
          };
        };
      };
    };
}
