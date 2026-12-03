{
  description = "marksBlog - Hugo site packaged and isolated with Nix";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
    blowfish = {
      url = "github:nunocoracao/blowfish/v3.11.0";
      flake = false;
    };
  };

  outputs = { self, nixpkgs, flake-utils, blowfish }:
    flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = import nixpkgs {
          inherit system;
        };
        lib = pkgs.lib;
        fs = lib.fileset;

        # Expose the Blowfish theme from the Nix store as a Hugo themesDir.
        hugoThemes = pkgs.linkFarm "hugo-themes" [
          {
            name = "blowfish";
            path = blowfish;
          }
        ];

        # Filter sources so edits to docs, CI, or editor configs do not
        # invalidate the Hugo site derivation cache.
        siteSrc = fs.toSource {
          root = ./.;
          fileset = fs.unions [
            ./archetypes
            ./assets
            ./config
            ./content
          ];
        };

        spellSrc = fs.toSource {
          root = ./.;
          fileset = fs.unions [
            ./cspell.config.yaml
            ./README.md
            ./archetypes
            ./content
          ];
        };

        site = pkgs.stdenvNoCC.mkDerivation {
          pname = "marks-blog";
          version = self.shortRev or self.dirtyShortRev or "dev";
          src = siteSrc;

          nativeBuildInputs = [ pkgs.hugo ];

          buildPhase = ''
            runHook preBuild
            export HOME="$TMPDIR"
            HUGO_ENVIRONMENT=production HUGO_ENV=production \
              hugo \
                --gc \
                --minify \
                --noBuildLock \
                --themesDir "${hugoThemes}" \
                --cacheDir "$TMPDIR/hugo_cache" \
                --destination "$out"
            runHook postBuild
          '';

          dontInstall = true;
        };

        servePkg = pkgs.writeShellApplication {
          name = "marks-blog-serve";
          runtimeInputs = [ pkgs.hugo ];
          text = ''
            exec hugo server \
              --buildDrafts \
              --buildFuture \
              --bind=0.0.0.0 \
              --baseURL=http://localhost:1313 \
              --port=1313 \
              --noTimes \
              --themesDir "${hugoThemes}" \
              "$@"
          '';
        };

        spellcheckPkg = pkgs.writeShellApplication {
          name = "marks-blog-spellcheck";
          runtimeInputs = [ pkgs.cspell ];
          text = ''
            exec cspell --config cspell.config.yaml --no-progress "**/*.md" "$@"
          '';
        };

        linkcheckPkg = pkgs.writeShellApplication {
          name = "marks-blog-linkcheck";
          runtimeInputs = [ pkgs.lychee ];
          text = ''
            export SSL_CERT_FILE="''${SSL_CERT_FILE:-${pkgs.cacert}/etc/ssl/certs/ca-bundle.crt}"
            exec lychee \
              --offline \
              --no-progress \
              --root-dir "${site}" \
              --remap 'https://delaportas\.se/ file://${site}/' \
              "${site}" \
              "$@"
          '';
        };

        serveApp = {
          type = "app";
          program = lib.getExe servePkg;
          meta.description = "Run the local Hugo development server with drafts and live reload";
        };
      in
      {
        packages = {
          inherit site;
          default = site;
        };

        apps = {
          serve = serveApp;
          default = serveApp;
          spellcheck = {
            type = "app";
            program = lib.getExe spellcheckPkg;
            meta.description = "Run cSpell across all Markdown files";
          };
          linkcheck = {
            type = "app";
            program = lib.getExe linkcheckPkg;
            meta.description = "Check internal links in the built Hugo site with lychee";
          };
        };

        checks = {
          inherit site;

          cspell = pkgs.runCommand "marks-blog-cspell" {
            nativeBuildInputs = [ pkgs.cspell ];
          } ''
            export HOME="$TMPDIR"
            cd "${spellSrc}"
            cspell --config cspell.config.yaml --no-progress "**/*.md"
            touch "$out"
          '';

          links = pkgs.runCommand "marks-blog-links" {
            nativeBuildInputs = [ pkgs.lychee ];
            SSL_CERT_FILE = "${pkgs.cacert}/etc/ssl/certs/ca-bundle.crt";
          } ''
            export HOME="$TMPDIR"
            lychee \
              --offline \
              --no-progress \
              --root-dir "${site}" \
              --remap 'https://delaportas\.se/ file://${site}/' \
              "${site}"
            touch "$out"
          '';
        };

        devShells.default = pkgs.mkShell {
          packages = [
            pkgs.hugo
            pkgs.nodejs
            pkgs.cspell
            pkgs.lychee
            pkgs.gh
          ];

          HUGO_THEMESDIR = "${hugoThemes}";

          shellHook = ''
            export NPM_CONFIG_PREFIX="$PWD/.cache/npm-global"
            export PATH="$NPM_CONFIG_PREFIX/bin:$PATH"

            echo "marksBlog Nix devShell"
            echo "  Hugo:   $(hugo version | awk '{print $2}')"
            echo "  Node:   $(node -v)"
            echo "  cSpell: $(cspell --version)"
            echo "  Theme:  blowfish v3.11.0 (Nix store)"
          '';
        };
      }
    );
}
