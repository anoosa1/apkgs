{
  perSystem = { pkgs, lib, ... }: {
    packages.dmenuscreenshot = pkgs.writeShellApplication {
      name = "dmenuscreenshot.sh";
      runtimeInputs = with pkgs; [ coreutils dmenu grim slurp wl-clipboard ];

      text = ''
        output="''${XDG_PICTURES_DIR:-$HOME/Pictures}/Screenshot_$(date '+%Y%m%d-%H%M%S').png"
        case "$(printf "a selected area\nfull screen\na selected area (copy)\nfull screen (copy)" | dmenu -l 6 -i -p "Screenshot which area?")" in
          "a selected area") grim -g "$(slurp)" "$output" ;;
          "full screen") grim "$output" ;;
          "a selected area (copy)") grim -g "$(slurp)" - | wl-copy ;;
          "full screen (copy)") grim - | wl-copy ;;
        esac
      '';

      meta = {
        description = "Screenshot menu for dmenu";
        license = lib.licenses.gpl3Only;
        platforms = lib.platforms.linux;
      };
    };
  };
}
