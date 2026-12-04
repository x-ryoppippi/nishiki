{ lib, ... }:
{
  perSystem =
    { config, pkgs, ... }:
    let
      treefmt = lib.getExe config.treefmt.build.wrapper;
      gitleaks = lib.getExe pkgs.gitleaks;
      vp = lib.getExe config.packages.vp;
      vpCheckGlob = map (ext: "**/*.${ext}") [
        "ts"
        "tsx"
        "js"
        "mjs"
        "json"
        "jsonc"
        "md"
        "yml"
        "yaml"
      ];
    in
    {
      repo-hooks = {
        check.enable = false;
        settings.hooks = {
          pre-commit = {
            fix = true;
            stash = "git";
            steps = {
              vp-check = {
                glob = vpCheckGlob;
                check = "${vp} check --no-error-on-unmatched-pattern {{files}}";
                fix = "${vp} check --fix --no-error-on-unmatched-pattern {{files}}";
              };
              treefmt = {
                glob = "**/*";
                depends = [ "vp-check" ];
                check = "${treefmt} --fail-on-change --no-cache {{files}}";
                fix = "${treefmt} {{files}}";
              };
              gitleaks = {
                depends = [
                  "vp-check"
                  "treefmt"
                ];
                check = "${gitleaks} protect --staged --config .gitleaks.toml";
              };
            };
          };

          pre-push.steps = {
            treefmt = {
              glob = "**/*";
              check = "${treefmt} --fail-on-change";
            };
            gitleaks.check = "${gitleaks} detect --config .gitleaks.toml";
            vp-check = {
              glob = vpCheckGlob;
              check = "${vp} run check";
            };
            vp-test = {
              glob = map (ext: "**/*.${ext}") [
                "ts"
                "tsx"
                "js"
                "json"
              ];
              depends = [
                "treefmt"
                "gitleaks"
                "vp-check"
              ];
              check = "${vp} run test";
            };
          };
        };
      };
    };
}
