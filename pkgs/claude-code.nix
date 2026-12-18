{
  perSystem = { pkgs, ... }: {
    packages.claude-code = pkgs.claude-code.override {
      manifest = {
        version = "2.1.352";
        platforms = {
          linux-x64 = {
            binary = "claude.zst";
            checksum = "300b913d935ff95808859086b1e9c5649cc1218ff62ec6922085f005719eb5db";
          };
          linux-arm64 = {
            binary = "claude.zst";
            checksum = "1f3b1201fc96e87f68cb2653db49673242c8b1035b24847db9e0db0354316a2b";
          };
        };
      };
    };
  };
}
