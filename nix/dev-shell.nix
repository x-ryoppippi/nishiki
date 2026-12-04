_: {
  perSystem =
    { config, pkgs, ... }:
    {
      devShells.default = pkgs.mkShellNoCC {
        buildInputs = with pkgs; [
          nodejs_24
          bun
          config.packages.pnpm
          config.packages.vp
          config.treefmt.build.wrapper
          nixfmt
          deadnix
          statix
          typos
          typos-lsp
          actionlint
          zizmor
          just
          config.repo-hooks.runner
          gitleaks
          jq
          git
          gh
          ast-grep
          ripgrep
          fd
        ];

        shellHook = ''
          # Install whenever the lockfile is newer than the last `just install`,
          # so a `git pull` that bumps dependencies does not leave a stale tree.
          if [ ! -e node_modules/.install-stamp ] || [ pnpm-lock.yaml -nt node_modules/.install-stamp ]; then
            echo "Installing dependencies..."
            just install
          fi

          ${config.repo-hooks.shellHook}
        '';
      };
    };
}
