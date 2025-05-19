# pkgs/scripts/se.nix
{
  pkgs
}:
pkgs.writeScriptBin "se.sh" ''
  #!${pkgs.dash}/bin/dash
  choice="$( ${pkgs.fd}/bin/fd --type=file --base-directory=$XDG_BIN_HOME | ${pkgs.skim}/bin/sk)"
  [ -f "$XDG_BIN_HOME/$choice" ] && $EDITOR "$XDG_BIN_HOME/$choice"
''
