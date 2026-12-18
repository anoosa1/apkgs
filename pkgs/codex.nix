{
  perSystem = { pkgs, lib, system, ... }: let
    hashes = {
      x86_64-linux = "sha256-2vAqw0F3XH8IBI03Dqf2XXyfrqxPa4iCelz1vVen4ck=";
      aarch64-linux = "sha256-zWz5JNAPMrSOwD11YCDit/yG1syioUdLdob2Jh0HV2M=";
    };
    target = "${pkgs.stdenv.hostPlatform.parsed.cpu.name}-unknown-linux-musl";
  in {
    packages.codex = pkgs.stdenvNoCC.mkDerivation (finalAttrs: {
      pname = "codex";
      version = "0.179.0";

      src = pkgs.fetchurl {
        url = "https://github.com/openai/codex/releases/download/rust-v${finalAttrs.version}/codex-package-${target}.tar.zst";
        hash = hashes.${system};
      };

      sourceRoot = ".";
      nativeBuildInputs = [
        pkgs.zstd
        pkgs.autoPatchelfHook
        pkgs.installShellFiles
      ];

      dontBuild = true;
      dontStrip = true;

      # Codex discovers its helpers and sandbox tools relative to the manifest.
      installPhase = ''
        runHook preInstall

        mkdir -p "$out"
        cp -r bin codex-package.json codex-path codex-resources "$out/"

        runHook postInstall
      '';

      postInstall = lib.optionalString (pkgs.stdenv.buildPlatform.canExecute pkgs.stdenv.hostPlatform) ''
        export HOME="$TMPDIR"
        installShellCompletion --cmd codex \
          --bash <("$out/bin/codex" completion bash) \
          --fish <("$out/bin/codex" completion fish) \
          --zsh <("$out/bin/codex" completion zsh)
      '';

      doInstallCheck = true;
      nativeInstallCheckInputs = [ pkgs.versionCheckHook ];

      meta = {
        description = "OpenAI coding agent for the terminal";
        homepage = "https://github.com/openai/codex";
        changelog = "https://github.com/openai/codex/releases/tag/rust-v${finalAttrs.version}";
        license = lib.licenses.asl20;
        sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
        platforms = lib.attrNames hashes;
        mainProgram = "codex";
      };
    });
  };
}
