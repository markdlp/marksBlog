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

        newPostPkg = pkgs.writeShellApplication {
          name = "marks-blog-new-post";
          runtimeInputs = [
            pkgs.hugo
            pkgs.jq
            pkgs.coreutils
            pkgs.gnused
            pkgs.gawk
          ];
          text = ''
            usage() {
              cat <<'EOF'
            Usage: nix run .#new-post -- [OPTIONS] [TITLE...]

            Create a new Hugo post bundle at content/posts/YYYY-MM-DD-<slug>/index.md
            with a clean /posts/<slug>/ URL and full Blowfish frontmatter.

            Options:
              -s, --slug <slug>        Override the auto-generated URL slug
              -d, --date <YYYY-MM-DD>  Override the folder date prefix (default: today)
              -i, --image <path>       Copy an image into the post folder as featured.<ext>
              -o, --open               Open the created index.md in your IDE/editor
                  --no-open            Do not automatically open the created file
              -h, --help               Show this help message
            EOF
            }

            slug=""
            post_date=""
            image_path=""
            open_mode="auto"
            title_parts=()

            while [ "$#" -gt 0 ]; do
              case "$1" in
                -s|--slug)
                  [ "$#" -ge 2 ] || { echo "Error: $1 requires a value" >&2; exit 1; }
                  slug="$2"
                  shift 2
                  ;;
                -d|--date)
                  [ "$#" -ge 2 ] || { echo "Error: $1 requires a value" >&2; exit 1; }
                  post_date="$2"
                  shift 2
                  ;;
                -i|--image)
                  [ "$#" -ge 2 ] || { echo "Error: $1 requires a value" >&2; exit 1; }
                  image_path="$2"
                  shift 2
                  ;;
                -o|--open)
                  open_mode="always"
                  shift
                  ;;
                --no-open)
                  open_mode="never"
                  shift
                  ;;
                -h|--help)
                  usage
                  exit 0
                  ;;
                --)
                  shift
                  while [ "$#" -gt 0 ]; do
                    title_parts+=("$1")
                    shift
                  done
                  ;;
                -*)
                  echo "Error: unknown option '$1'" >&2
                  usage >&2
                  exit 1
                  ;;
                *)
                  title_parts+=("$1")
                  shift
                  ;;
              esac
            done

            # Resolve optional image path before changing directory to repo root.
            if [ -n "$image_path" ]; then
              if [ ! -f "$image_path" ]; then
                echo "Error: image file not found: $image_path" >&2
                exit 1
              fi
              image_path="$(realpath "$image_path")"
            fi

            # Locate the repository root.
            repo_root="$PWD"
            while [ "$repo_root" != "/" ] && [ ! -f "$repo_root/config/_default/hugo.toml" ]; do
              repo_root="$(dirname "$repo_root")"
            done
            if [ ! -f "$repo_root/config/_default/hugo.toml" ]; then
              echo "Error: could not find config/_default/hugo.toml in current or parent directories" >&2
              exit 1
            fi
            cd "$repo_root"

            title="''${title_parts[*]:-}"
            if [ -z "$title" ]; then
              if [ -t 0 ]; then
                read -rp "Post title: " title
              else
                echo "Error: post title is required" >&2
                usage >&2
                exit 1
              fi
            fi

            # Trim surrounding whitespace from title.
            title="$(printf '%s' "$title" | sed -E 's/^[[:space:]]+//; s/[[:space:]]+$//')"
            if [ -z "$title" ]; then
              echo "Error: post title cannot be empty" >&2
              exit 1
            fi

            if [ -z "$slug" ]; then
              slug="$(printf '%s' "$title" \
                | tr '[:upper:]' '[:lower:]' \
                | sed -E 's/[^a-z0-9]+/-/g; s/^-+//; s/-+$//')"
            else
              slug="$(printf '%s' "$slug" \
                | tr '[:upper:]' '[:lower:]' \
                | sed -E 's/[^a-z0-9]+/-/g; s/^-+//; s/-+$//')"
            fi

            if [ -z "$slug" ]; then
              echo "Error: could not derive a URL slug from title '$title'; pass --slug <slug>" >&2
              exit 1
            fi

            custom_date="false"
            if [ -z "$post_date" ]; then
              post_date="$(date +%Y-%m-%d)"
            elif ! printf '%s' "$post_date" | grep -Eq '^[0-9]{4}-[0-9]{2}-[0-9]{2}$'; then
              echo "Error: --date must use YYYY-MM-DD format (got '$post_date')" >&2
              exit 1
            else
              custom_date="true"
            fi

            bundle_rel="posts/''${post_date}-''${slug}"
            target_dir="content/''${bundle_rel}"
            target_file="''${target_dir}/index.md"

            if [ -e "$target_dir" ]; then
              echo "Error: post directory already exists: $target_dir" >&2
              exit 1
            fi

            for existing in content/posts/"''${slug}" content/posts/*-"''${slug}"; do
              if [ -e "$existing" ]; then
                echo "Error: a post with slug '$slug' already exists at '$existing'; pass --slug to choose a unique URL slug" >&2
                exit 1
              fi
            done

            hugo new content \
              --themesDir "${hugoThemes}" \
              "''${bundle_rel}/index.md"

            quoted_title="$(jq -Rn --arg t "$title" '$t')"
            quoted_slug="$(jq -Rn --arg s "$slug" '$s')"
            NEW_TITLE="$quoted_title" NEW_SLUG="$quoted_slug" NEW_DATE="$post_date" CUSTOM_DATE="$custom_date" awk '
              !title_done && /^title:/ { print "title: " ENVIRON["NEW_TITLE"]; title_done=1; next }
              !date_done && ENVIRON["CUSTOM_DATE"] == "true" && /^date:/ { print "date: " ENVIRON["NEW_DATE"]; date_done=1; next }
              !slug_done && /^slug:/ { print "slug: " ENVIRON["NEW_SLUG"]; slug_done=1; next }
              { print }
            ' "$target_file" > "''${target_file}.tmp"
            mv "''${target_file}.tmp" "$target_file"

            if [ -n "$image_path" ]; then
              ext="''${image_path##*.}"
              ext="$(printf '%s' "$ext" | tr '[:upper:]' '[:lower:]')"
              if [ -z "$ext" ] || [ "$ext" = "$image_path" ]; then
                echo "Error: could not determine file extension for image '$image_path'" >&2
                exit 1
              fi
              cp "$image_path" "''${target_dir}/featured.''${ext}"
              echo "Copied featured image: ''${target_dir}/featured.''${ext}"
            fi

            echo "Created post: $target_file"
            echo "Preview URL:  http://localhost:1313/posts/''${slug}/"

            should_open="false"
            case "$open_mode" in
              always) should_open="true" ;;
              never)  should_open="false" ;;
              auto)
                if [ -n "''${VSCODE_IPC_HOOK_CLI:-}" ] || [ "''${TERM_PROGRAM:-}" = "vscode" ]; then
                  should_open="true"
                fi
                ;;
            esac

            if [ "$should_open" = "true" ]; then
              if command -v antigravity-ide >/dev/null 2>&1; then
                antigravity-ide -r "$target_file"
              elif command -v agy-ide >/dev/null 2>&1; then
                agy-ide -r "$target_file"
              elif command -v code >/dev/null 2>&1; then
                code -r "$target_file"
              elif command -v antigravity >/dev/null 2>&1; then
                antigravity -r "$target_file"
              elif [ -n "''${EDITOR:-}" ]; then
                "$EDITOR" "$target_file"
              fi
            fi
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
          new-post = {
            type = "app";
            program = lib.getExe newPostPkg;
            meta.description = "Create a new dated Hugo post bundle from a title";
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
