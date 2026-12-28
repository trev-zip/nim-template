{
  description = "nim template";

  nixConfig = {
    extra-substituters = [
      "https://nix.trev.zip"
    ];
    extra-trusted-public-keys = [
      "trev:I39N/EsnHkvfmsbx8RUW+ia5dOzojTQNCTzKYij1chU="
    ];
  };

  inputs = {
    systems.url = "github:spotdemo4/systems";
    nixpkgs.url = "github:nixos/nixpkgs/nixpkgs-unstable";
    trevpkgs = {
      url = "github:spotdemo4/trevpkgs";
      inputs.systems.follows = "systems";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      self,
      trevpkgs,
      ...
    }:
    trevpkgs.libs.mkFlake (
      system: pkgs: {

        # nix develop [#...]
        devShells = {
          default = pkgs.mkShell {
            shellHook = pkgs.trev.shellhook.ref;
            packages = with pkgs; [
              # nim
              nim
              nimble
              nimlangserver
              nph

              vscode-json-languageserver # json
              yaml-language-server # yaml
              tombi # toml
              oxfmt # format

              # nix
              nixd
              nixfmt

              # util
              treefmt
              trev.bumper
            ];
          };

          bump = pkgs.mkShell {
            packages = with pkgs; [
              trev.bumper
            ];
          };

          release = pkgs.mkShell {
            packages = with pkgs; [
              trev.flake-release
            ];
          };

          update = pkgs.mkShell {
            packages = with pkgs; [
              trev.renovate
            ];
          };

          vulnerable = pkgs.mkShell {
            packages = with pkgs; [
              flake-checker # nix
              zizmor # actions
            ];
          };
        };

        # nix build [#...]
        packages = {
          default = pkgs.trev.libs.mkNimPackage (
            final: with pkgs.lib; {
              pname = "nim-template";
              version = "0.0.1";

              src = fileset.toSource {
                root = ./.;
                fileset = fileset.unions [
                  ./config.nims
                  ./LICENSE
                  ./nim_template.nimble
                  ./nimble.lock
                  ./src
                  ./tests
                ];
              };

              doInstallCheck = true;
              installCheckPhase = ''
                runHook preInstallCheck
                test "$("$out/bin/nim_template")" = "Hello, world!"
                runHook postInstallCheck
              '';

              meta = {
                mainProgram = "nim_template";
                description = "nim template";
                license = licenses.mit;
                platforms = platforms.all;
                homepage = "https://trev.zip/template/nim";
                downloadPage = "https://trev.zip/template/nim/releases";
                changelog = "https://trev.zip/template/nim/releases/tag/v${final.version}";
                sourceProvenance = [ sourceTypes.fromSource ];
                maintainers = [ maintainers.spotdemo4 ];
              };
            }
          );
        };

        # nix build #images.[...]
        images = {
          default = pkgs.trev.libs.mkImage {
            src = self.packages.${system}.default;
          };
        };

        # nix flake init -t git+https://trev.zip/template/nim
        templates = {
          default = {
            path = ./.;
            description = "nim template";
            welcomeText = ''
              # nim template

              `init.sh` requires a git repository with an `origin` remote:

              ```sh
              git init
              git remote add origin <url>
              bash init.sh "Title" "Description"
              ```
            '';
          };
        };

        # nix fmt
        formatter = pkgs.treefmt.withConfig {
          configFile = ./treefmt.toml;
          runtimeInputs = with pkgs; [
            nph
            nixfmt
            oxfmt
          ];
        };

        # nix flake check
        checks = pkgs.trev.libs.mkChecks {
          # in the package's build environment, whose config.nims has the
          # packages in nimble.lock on nim's path. The configure phase adds to
          # config.nims, so nph checks the source as it is in $src
          nim-lint = {
            src = self.packages.${system}.default;
            packages = with pkgs; [
              nph
            ];
            script = ''
              nph --check "$src"
              # an assignment fails with find, and a loop over nothing would pass
              sources=$(find src tests -name '*.nim')
              if [[ -z $sources ]]; then
                echo "no Nim sources in src or tests" >&2
                exit 1
              fi
              for source in $sources; do
                nim check --hints:off --styleCheck:usages --styleCheck:error "$source"
              done
            '';
          };

          init = {
            root = ./.;
            packages = with pkgs; [
              git
              nim
              jq
              shellcheck
              self.formatter.${system}
            ];
            # nim compiles with the C compiler its wrapper was built with, which
            # links with the SDK on macOS. Checks have no C compiler to bring it in.
            buildInputs = pkgs.lib.optionals pkgs.stdenv.hostPlatform.isDarwin [ pkgs.apple-sdk ];
            script = ''
              shellcheck init.sh init.test.sh
              bash init.test.sh
            '';
          };

          nix = {
            root = ./.;
            filter = file: file.hasExt "nix";
            packages = with pkgs; [
              nixfmt
            ];
            script = ''
              nixfmt --check "$file"
            '';
          };

          actions-gh = {
            root = ./.github/workflows;
            filter = file: file.hasExt "yaml";
            packages = with pkgs; [
              action-validator
              zizmor
            ];
            script = ''
              action-validator "$file"
              zizmor --offline "$file"
            '';
          };

          actions-fj = {
            root = ./.forgejo/workflows;
            filter = file: file.hasExt "yaml";
            packages = with pkgs; [
              forgejo-runner
              zizmor
            ];
            script = ''
              forgejo-runner validate --workflow --path "$file"
              zizmor --offline "$file"
            '';
          };

          actions-gt = {
            root = ./.gitea/workflows;
            filter = file: file.hasExt "yaml";
            packages = with pkgs; [
              action-validator
              gitea-actions-runner
              zizmor
            ];
            script = ''
              gitea-runner exec --list --workflows "$file"
              action-validator "$file"
              zizmor --offline "$file"
            '';
          };

          renovate-gh = {
            root = ./.github;
            files = ./.github/renovate.jsonc;
            packages = with pkgs; [
              trev.renovate
            ];
            script = ''
              renovate-config-validator renovate.jsonc
            '';
          };

          renovate-fj = {
            root = ./.forgejo;
            files = ./.forgejo/renovate.jsonc;
            packages = with pkgs; [
              trev.renovate
            ];
            script = ''
              renovate-config-validator renovate.jsonc
            '';
          };

          renovate-gt = {
            root = ./.gitea;
            files = ./.gitea/renovate.jsonc;
            packages = with pkgs; [
              trev.renovate
            ];
            script = ''
              renovate-config-validator renovate.jsonc
            '';
          };

          config = {
            root = ./.;
            filter =
              file:
              file.hasExt "json"
              || file.hasExt "jsonc"
              || file.hasExt "yaml"
              || file.hasExt "toml"
              || file.hasExt "md";
            packages = with pkgs; [
              oxfmt
            ];
            script = ''
              oxfmt --check
            '';
          };
        };
      }
    );
}
