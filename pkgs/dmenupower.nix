{
  perSystem = { pkgs, lib, ... }: {
    packages.dmenupower = pkgs.writeShellApplication {
      name = "dmenupower.sh";
      runtimeInputs = with pkgs; [ dmenu rmpc swaylock niri systemd ];

      text = ''
        case "$(printf " lock\n exit niri\n hibernate\n reboot\n shutdown\n sleep" | dmenu -i -p 'Action: ')" in
          " lock") rmpc pause || true; swaylock ;;
          " exit niri") niri msg action quit ;;
          " hibernate") swaylock; systemctl hibernate -i ;;
          " sleep") swaylock; systemctl suspend -i ;;
          " reboot") systemctl reboot -i ;;
          " shutdown") systemctl poweroff -i ;;
          *) exit 1 ;;
        esac
      '';

      meta = {
        description = "Power menu for dmenu";
        license = lib.licenses.gpl3Only;
        platforms = lib.platforms.linux;
      };
    };
  };
}
