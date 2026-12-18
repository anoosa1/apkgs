{
  perSystem = { pkgs, lib, ... }: {
    packages.se = pkgs.writeShellApplication {
      name = "se.sh";
      runtimeInputs = with pkgs; [ fd skim ];

      text = ''
        choice="$(fd --type=file --base-directory="$XDG_BIN_HOME" | sk)"
        if [ -f "$XDG_BIN_HOME/$choice" ]; then
          "$EDITOR" "$XDG_BIN_HOME/$choice"
        fi
      '';

      meta = {
        description = "Pick a script to edit";
        license = lib.licenses.gpl3Only;
        platforms = lib.platforms.linux;
      };
    };
  };
}
