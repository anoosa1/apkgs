# apkgs

Personal packages for x86-64 and AArch64 Linux. Some packages require local
project checkouts or separately licensed assets.

```sh
nix build .#awm
nix run .#zigpeek -- --help
nix run .#antigravity-cli -- --version
nix run .#claude-code -- --version
nix run .#codex -- --version
nix flake check --all-systems --no-build
```

## Use from NixOS

Add the input to the consuming flake.

```nix
inputs.apkgs = {
  url = "github:anoosa1/apkgs";
  inputs.nixpkgs.follows = "nixpkgs";
};
```

With `inputs` in scope, a NixOS module can use the namespaced overlay.

```nix
{ pkgs, ... }: {
  nixpkgs.overlays = [ inputs.apkgs.overlays.default ];
  environment.systemPackages = [ pkgs.apkgs.wptui ];
}
```

The flake also exports `nixosModules.awm`, `nixosModules.atk-greeter`,
`homeModules.awm` and `homeModules.ashell`. These modules use the flake's
packages directly, so the overlay is optional.

## Licensed fonts

Comic Code and Font Awesome Pro use separate, non-flake inputs. Their default
directories are `~/.local/share/apkgs/fonts/comic-code` and
`~/.local/share/apkgs/fonts/font-awesome-pro` on this machine. Keep the font
files outside this repository. A consuming flake can point either input at a
private source, for example with `inputs.apkgs.inputs.comic-code.url`.

## Maintain packages

Declare a project's source in [flake.nix](flake.nix) with `flake = false`.
Add a flake-parts module under `pkgs/` and make sure Git tracks it.
`import-tree` discovers the modules automatically. Prefix files intended for
manual import with `_`, as in [Neovim's config](pkgs/neovim/_config.nix).

Use `perSystem` to define `packages.<name>` and `self'.packages` to depend on
another package. See [awm](pkgs/awm/package.nix) and
[the shared script recipes](pkgs/scripts/default.nix).

The awm, atk and ashell inputs point at local Git checkouts under
`~/.t3/projects`. After committing source changes, run `nix flake update awm`
or `nix flake update atk ashell`. The latter two share a Cargo workspace
layout at build time. For a one-off build from a working tree, use
`nix build .#awm --override-input awm path:/absolute/path/to/awm`.

T3 Code and wptui use release tags. When bumping a tag, update the package
version and dependency hashes alongside the lockfile. Prayer Times uses a
hash-pinned download. Stardew Valley requires the GOG Linux offline installer.
Add the file named in [the recipe](pkgs/stardew-valley.nix) to the store with
`nix-store --add-fixed sha256 <filename>` or override the package's `src` privately.

The three AI CLIs pin official Linux binaries for both architectures.
Update the version and hashes in each recipe using the upstream release data.

| Package | Command | Release data |
| --- | --- | --- |
| [Antigravity CLI](pkgs/antigravity-cli.nix) | `agy` | [Latest version](https://storage.googleapis.com/antigravity-public/antigravity-cli/latest) and `<version>/manifest.json` |
| [Claude Code](pkgs/claude-code.nix) | `claude` | [Latest version](https://downloads.claude.ai/claude-code-releases/latest) and `<version>/manifest.zst.json` |
| [Codex](pkgs/codex.nix) | `codex` | [Latest release](https://github.com/openai/codex/releases/latest) and its `codex-package-*-unknown-linux-musl.tar.zst` assets |
