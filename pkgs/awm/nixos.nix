{ self, ... }: {
  flake.nixosModules.awm = { pkgs, lib, config, ... }:
    let
      cfg = config.programs.awm;
      inherit (lib) mkEnableOption mkOption types mkIf literalExpression;

      # export the environment to systemd/dbus, then start the session
      # target so graphical-session.target units (ashell) come up
      startup = "dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP DISPLAY AWM_SOCKET && systemctl --user start awm-session.target";

      session = pkgs.writeShellScript "awm-session" ''
        export XDG_SESSION_TYPE=wayland
        ${lib.getExe cfg.package} -s '${startup}'
        systemctl --user stop awm-session.target
      '';

      sessionPackage = pkgs.runCommand "awm-session" { passthru.providedSessions = [ "awm" ]; } ''
        mkdir -p $out/share/wayland-sessions
        cat > $out/share/wayland-sessions/awm.desktop <<EOF
        [Desktop Entry]
        Name=awm
        Comment=dwl-inspired Wayland compositor
        Exec=${session}
        Type=Application
        DesktopNames=awm
        EOF
      '';
    in
    {
      options.programs.awm = {
        enable = mkEnableOption "the awm Wayland compositor";

        package = mkOption {
          type = types.package;
          default = self.packages.${pkgs.stdenv.hostPlatform.system}.awm;
          defaultText = literalExpression "apkgs.packages.\${pkgs.stdenv.hostPlatform.system}.awm";
          description = "The awm package to use.";
        };
      };

      config = mkIf cfg.enable {
        environment.systemPackages = [ cfg.package ];

        services.displayManager.sessionPackages = [ sessionPackage ];

        xdg.portal = {
          enable = lib.mkDefault true;
          extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
          config.common.default = lib.mkDefault [ "gtk" ];
        };

        systemd.user.targets.awm-session = {
          description = "awm session";
          bindsTo = [ "graphical-session.target" ];
          wants = [ "graphical-session-pre.target" ];
          after = [ "graphical-session-pre.target" ];
        };
      };
    };
}
