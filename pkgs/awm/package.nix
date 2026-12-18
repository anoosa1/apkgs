{ inputs, ... }: {
  perSystem = { pkgs, lib, ... }: let
    # libEGL (khronos-egl "dynamic") and libwayland-egl are dlopen()ed
    runtimeLibs = with pkgs; [
      wayland libxkbcommon libinput udev seatd mesa libgbm libdrm libglvnd
      libx11 libxcursor libxrandr libxi
    ];
  in {
    packages.awm = pkgs.rustPlatform.buildRustPackage {
      pname = "awm";
      version = "0.1.0";

      src = inputs.awm;

      cargoLock.lockFile = "${inputs.awm}/Cargo.lock";

      nativeBuildInputs = [
        pkgs.pkg-config
        pkgs.makeWrapper
      ];

      buildInputs = runtimeLibs;

      # tests/smoke.sh needs a GL driver and real clients
      doCheck = false;

      postInstall = ''
        wrapProgram $out/bin/awm \
          --prefix LD_LIBRARY_PATH : ${lib.makeLibraryPath runtimeLibs} \
          --prefix PATH : ${lib.makeBinPath [ pkgs.xwayland-satellite pkgs.xwayland ]}
      '';

      meta = with lib; {
        description = "A dwl-inspired tiling Wayland compositor written in Rust";
        license = licenses.mit;
        platforms = platforms.linux;
        mainProgram = "awm";
      };
    };
  };
}
