# pkgs/scripts/se.nix
{
 pkgs
}:
pkgs.writeShellScriptBin "se.sh" ''
  choice="$( ${pkgs.fd}/bin/fd --type=file --base-directory=$XDG_BIN_HOME | ${pkgs.skim}/bin/sk)"
  [ -f "$XDG_BIN_HOME/$choice" ] && $EDITOR "$XDG_BIN_HOME/$choice"
''
