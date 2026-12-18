{ inputs, ... }: {
  perSystem = { pkgs, lib, ... }: {
    packages.zigpeek = pkgs.python3Packages.buildPythonApplication {
      pname = "zigpeek";
      version = "0.6.0";
      src = inputs.zigpeek;
      pyproject = true;

      build-system = [ pkgs.python3Packages.hatchling ];

      dependencies = with pkgs.python3Packages; [
        wasmtime
        httpx
        beautifulsoup4
        lxml
        textual
      ];

      # The upstream wheel pins minor versions more tightly than nixpkgs.
      pythonRelaxDeps = [ "beautifulsoup4" "lxml" "wasmtime" ];
      pythonImportsCheck = [ "zigpeek.cli" ];

      meta = {
        description = "Fast CLI for the Zig standard library";
        homepage = "https://github.com/TanGentleman/zigpeek";
        license = lib.licenses.mit;
        platforms = lib.platforms.linux;
        mainProgram = "zigpeek";
      };
    };
  };
}
