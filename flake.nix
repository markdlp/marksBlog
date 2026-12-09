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
            ./i18n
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
            pkgs.findutils
            pkgs.gnused
            pkgs.gawk
          ];
          text = ''
            usage() {
              cat <<'EOF'
            Usage: nix run .#new-post -- [OPTIONS] [TITLE...]

            Create a new Hugo post bundle at:
              content/posts/[<subdir>/]YYYY-MM-DD-<slug>/index[.el].md
            with clean URLs and Blowfish frontmatter.

            Options:
              -l, --lang <en|el|both>   Language file(s) to create (default: en)
              -b, --bilingual           Shorthand for --lang both (index.md + index.el.md)
                  --el-title <title>    Greek title for index.el.md (defaults to main title)
                  --series <name>       Add post to a series (sets series/series_order and
                                        groups under content/posts/<series-slug>/ unless
                                        --dir or --flat is passed)
                  --el-series <name>    Greek series name for index.el.md (defaults to --series)
                  --series-order <N>    Explicit series_order integer (default: auto next)
                  --dir <subdir>        Place bundle under content/posts/<subdir>/
                  --flat                Keep bundle directly in content/posts/ even with --series
              -k, --kind <archetype>    Hugo archetype under archetypes/ (e.g. default, media)
              -s, --slug <slug>         Override the auto-generated URL slug
              -d, --date <YYYY-MM-DD>   Override the folder date prefix and frontmatter date
              -i, --image <path>        Copy an image into the post folder as featured.<ext>
              -o, --open                Open created file(s) in your IDE/editor
                  --no-open             Do not automatically open created file(s)
              -h, --help                Show this help message
            EOF
            }

            slugify() {
              printf '%s' "$1" \
                | tr '[:upper:]' '[:lower:]' \
                | sed -E 's/[^a-z0-9]+/-/g; s/^-+//; s/-+$//'
            }

            trim_ws() {
              printf '%s' "$1" | sed -E 's/^[[:space:]]+//; s/[[:space:]]+$//'
            }

            next_series_order() {
              local target_series="$1"
              local scan_name="$2"
              local existing_files=()

              if [ -d "content/posts" ]; then
                while IFS= read -r -d "" file; do
                  existing_files+=("$file")
                done < <(find content/posts -type f -name "$scan_name" -print0)
              fi

              if [ "''${#existing_files[@]}" -eq 0 ]; then
                printf '1\n'
                return
              fi

              TARGET_SERIES="$target_series" awk '
                BEGIN {
                  target = tolower(ENVIRON["TARGET_SERIES"])
                  max_order = 0
                  matched_count = 0
                }
                FNR == 1 {
                  in_fm = 0
                  in_series_list = 0
                  matched = 0
                  order = 0
                  if ($0 ~ /^---[[:space:]]*$/) {
                    in_fm = 1
                    next
                  }
                }
                in_fm {
                  if ($0 ~ /^---[[:space:]]*$/) {
                    if (matched) {
                      matched_count++
                      if (order > max_order) max_order = order
                    }
                    in_fm = 0
                    in_series_list = 0
                    next
                  }
                  if ($0 ~ /^series[[:space:]]*:/) {
                    in_series_list = 0
                    line = $0
                    sub(/^series[[:space:]]*:[[:space:]]*/, "", line)
                    if (line ~ /^\[/) {
                      sub(/^\[/, "", line)
                      sub(/\].*$/, "", line)
                      n = split(line, items, ",")
                      for (i = 1; i <= n; i++) {
                        item = items[i]
                        gsub(/^[[:space:]"'"'"']+|[[:space:]"'"'"']+$/, "", item)
                        if (tolower(item) == target) matched = 1
                      }
                    } else if (line == "") {
                      in_series_list = 1
                    }
                    next
                  }
                  if (in_series_list) {
                    if ($0 ~ /^[[:space:]]*-[[:space:]]*/) {
                      item = $0
                      sub(/^[[:space:]]*-[[:space:]]*/, "", item)
                      gsub(/^[[:space:]"'"'"']+|[[:space:]"'"'"']+$/, "", item)
                      if (tolower(item) == target) matched = 1
                      next
                    } else {
                      in_series_list = 0
                    }
                  }
                  if ($0 ~ /^series_order[[:space:]]*:/) {
                    val = $0
                    sub(/^series_order[[:space:]]*:[[:space:]]*/, "", val)
                    sub(/[[:space:]#].*$/, "", val)
                    if (val ~ /^[0-9]+$/) order = val + 0
                    next
                  }
                }
                END {
                  if (max_order > 0) print max_order + 1
                  else print matched_count + 1
                }
              ' "''${existing_files[@]}"
            }

            lang="en"
            el_title=""
            series_name=""
            el_series_name=""
            series_order=""
            custom_dir=""
            flat_mode="false"
            kind=""
            slug=""
            post_date=""
            image_path=""
            open_mode="auto"
            title_parts=()

            while [ "$#" -gt 0 ]; do
              case "$1" in
                -l|--lang)
                  [ "$#" -ge 2 ] || { echo "Error: $1 requires a value (en, el, or both)" >&2; exit 1; }
                  lang="$2"
                  shift 2
                  ;;
                -b|--bilingual)
                  lang="both"
                  shift
                  ;;
                --el-title)
                  [ "$#" -ge 2 ] || { echo "Error: $1 requires a value" >&2; exit 1; }
                  el_title="$2"
                  shift 2
                  ;;
                --series)
                  [ "$#" -ge 2 ] || { echo "Error: $1 requires a value" >&2; exit 1; }
                  series_name="$2"
                  shift 2
                  ;;
                --el-series)
                  [ "$#" -ge 2 ] || { echo "Error: $1 requires a value" >&2; exit 1; }
                  el_series_name="$2"
                  shift 2
                  ;;
                --series-order)
                  [ "$#" -ge 2 ] || { echo "Error: $1 requires a value" >&2; exit 1; }
                  series_order="$2"
                  shift 2
                  ;;
                --dir)
                  [ "$#" -ge 2 ] || { echo "Error: $1 requires a value" >&2; exit 1; }
                  custom_dir="$2"
                  shift 2
                  ;;
                --flat)
                  flat_mode="true"
                  shift
                  ;;
                -k|--kind)
                  [ "$#" -ge 2 ] || { echo "Error: $1 requires a value" >&2; exit 1; }
                  kind="$2"
                  shift 2
                  ;;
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

            case "$lang" in
              en|el|both) ;;
              *)
                echo "Error: --lang must be one of 'en', 'el', or 'both' (got '$lang')" >&2
                exit 1
                ;;
            esac

            if [ -n "$custom_dir" ] && [ "$flat_mode" = "true" ]; then
              echo "Error: --dir and --flat cannot be used together" >&2
              exit 1
            fi

            series_name="$(trim_ws "$series_name")"
            el_series_name="$(trim_ws "$el_series_name")"
            el_title="$(trim_ws "$el_title")"

            if [ -n "$series_order" ]; then
              if [ -z "$series_name" ]; then
                echo "Error: --series-order requires --series" >&2
                exit 1
              fi
              if ! printf '%s' "$series_order" | grep -Eq '^[1-9][0-9]*$'; then
                echo "Error: --series-order must be a positive integer (got '$series_order')" >&2
                exit 1
              fi
            fi

            if [ -n "$el_series_name" ] && [ -z "$series_name" ]; then
              echo "Error: --el-series requires --series" >&2
              exit 1
            fi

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

            if [ -n "$kind" ]; then
              if printf '%s' "$kind" | grep -Eq '[/\\]|\.\.'; then
                echo "Error: invalid archetype name '$kind'" >&2
                exit 1
              fi
              if [ ! -f "archetypes/''${kind}.md" ]; then
                echo "Error: archetype not found: archetypes/''${kind}.md" >&2
                exit 1
              fi
            fi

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

            title="$(trim_ws "$title")"
            if [ -z "$title" ]; then
              echo "Error: post title cannot be empty" >&2
              exit 1
            fi

            if [ -z "$slug" ]; then
              slug="$(slugify "$title")"
            else
              slug="$(slugify "$slug")"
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

            # Determine optional subdirectory under content/posts/.
            subdir=""
            if [ -n "$custom_dir" ]; then
              subdir="$(printf '%s' "$custom_dir" | sed -E 's#^/+##; s#/+$##')"
              if [ -z "$subdir" ] \
                || printf '%s' "$subdir" | grep -Eq '(^|/)\.\.?(/|$)' \
                || ! printf '%s' "$subdir" | grep -Eq '^[a-zA-Z0-9/_-]+$'; then
                echo "Error: invalid --dir '$custom_dir' (use a relative path under content/posts/)" >&2
                exit 1
              fi
            elif [ -n "$series_name" ] && [ "$flat_mode" != "true" ]; then
              subdir="$(slugify "$series_name")"
              if [ -z "$subdir" ]; then
                echo "Error: could not derive ASCII folder name from series '$series_name'; pass --dir <subdir> or --flat" >&2
                exit 1
              fi
            fi

            if [ -n "$series_name" ] && [ -z "$series_order" ]; then
              scan_file="index.md"
              if [ "$lang" = "el" ]; then
                scan_file="index.el.md"
              fi
              series_order="$(next_series_order "$series_name" "$scan_file")"
            fi

            if [ -n "$subdir" ]; then
              parent_rel="posts/''${subdir}"
              url_prefix="/posts/''${subdir}"
            else
              parent_rel="posts"
              url_prefix="/posts"
            fi

            bundle_rel="''${parent_rel}/''${post_date}-''${slug}"
            target_dir="content/''${bundle_rel}"

            if [ -e "$target_dir" ]; then
              echo "Error: post directory already exists: $target_dir" >&2
              exit 1
            fi

            if [ -d "content/''${parent_rel}" ]; then
              for existing in "content/''${parent_rel}/''${slug}" "content/''${parent_rel}/"*"-''${slug}"; do
                if [ -e "$existing" ]; then
                  echo "Error: a post with slug '$slug' already exists at '$existing'; pass --slug to choose a unique URL slug" >&2
                  exit 1
                fi
              done
            fi

            create_lang_file() {
              local filename="$1"
              local file_title="$2"
              local file_series="$3"
              local target_file="''${target_dir}/''${filename}"
              local hugo_args=(new content --themesDir "${hugoThemes}")
              if [ -n "$kind" ]; then
                hugo_args+=(--kind "$kind")
              fi

              hugo "''${hugo_args[@]}" "''${bundle_rel}/''${filename}"

              local quoted_title quoted_slug quoted_series
              quoted_title="$(jq -Rn --arg t "$file_title" '$t')"
              quoted_slug="$(jq -Rn --arg s "$slug" '$s')"
              quoted_series=""
              if [ -n "$file_series" ]; then
                quoted_series="$(jq -Rn --arg s "$file_series" '$s')"
              fi

              NEW_TITLE="$quoted_title" \
              NEW_SLUG="$quoted_slug" \
              NEW_DATE="$post_date" \
              CUSTOM_DATE="$custom_date" \
              NEW_SERIES="$quoted_series" \
              NEW_SERIES_ORDER="$series_order" \
              awk '
                BEGIN {
                  fm_state = 0
                  title_done = 0
                  date_done = 0
                  lastmod_done = 0
                  slug_done = 0
                  series_done = 0
                  order_done = 0
                }
                fm_state == 0 && /^---[[:space:]]*$/ {
                  fm_state = 1
                  print
                  next
                }
                fm_state == 1 && /^---[[:space:]]*$/ {
                  if (ENVIRON["NEW_SERIES"] != "" && !series_done) {
                    print "series: [" ENVIRON["NEW_SERIES"] "]"
                  }
                  if (ENVIRON["NEW_SERIES"] != "" && ENVIRON["NEW_SERIES_ORDER"] != "" && !order_done) {
                    print "series_order: " ENVIRON["NEW_SERIES_ORDER"]
                  }
                  fm_state = 2
                  print
                  next
                }
                fm_state == 1 {
                  if (!title_done && /^title:/) {
                    print "title: " ENVIRON["NEW_TITLE"]
                    title_done = 1
                    next
                  }
                  if (!date_done && ENVIRON["CUSTOM_DATE"] == "true" && /^date:/) {
                    print "date: " ENVIRON["NEW_DATE"]
                    date_done = 1
                    next
                  }
                  if (!lastmod_done && ENVIRON["CUSTOM_DATE"] == "true" && /^(#[[:space:]]*)?lastmod:/) {
                    if (/^#/) print "# lastmod: " ENVIRON["NEW_DATE"]
                    else print "lastmod: " ENVIRON["NEW_DATE"]
                    lastmod_done = 1
                    next
                  }
                  if (!slug_done && /^slug:/) {
                    print "slug: " ENVIRON["NEW_SLUG"]
                    slug_done = 1
                    next
                  }
                  if (ENVIRON["NEW_SERIES"] != "" && !series_done && /^(#[[:space:]]*)?series:/) {
                    print "series: [" ENVIRON["NEW_SERIES"] "]"
                    series_done = 1
                    next
                  }
                  if (ENVIRON["NEW_SERIES"] != "" && ENVIRON["NEW_SERIES_ORDER"] != "" && !order_done && /^(#[[:space:]]*)?series_order:/) {
                    print "series_order: " ENVIRON["NEW_SERIES_ORDER"]
                    order_done = 1
                    next
                  }
                }
                { print }
              ' "$target_file" > "''${target_file}.tmp"
              mv "''${target_file}.tmp" "$target_file"
            }

            created_files=()
            if [ "$lang" = "en" ] || [ "$lang" = "both" ]; then
              create_lang_file "index.md" "$title" "$series_name"
              created_files+=("''${target_dir}/index.md")
            fi

            if [ "$lang" = "el" ] || [ "$lang" = "both" ]; then
              greek_title="''${el_title:-$title}"
              greek_series="''${el_series_name:-$series_name}"
              create_lang_file "index.el.md" "$greek_title" "$greek_series"
              created_files+=("''${target_dir}/index.el.md")
            fi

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

            for created in "''${created_files[@]}"; do
              echo "Created post: $created"
            done
            if [ "$lang" = "en" ] || [ "$lang" = "both" ]; then
              echo "Preview URL (EN): http://localhost:1313''${url_prefix}/''${slug}/"
            fi
            if [ "$lang" = "el" ] || [ "$lang" = "both" ]; then
              echo "Preview URL (EL): http://localhost:1313/el''${url_prefix}/''${slug}/"
            fi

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
                antigravity-ide -r "''${created_files[@]}"
              elif command -v agy-ide >/dev/null 2>&1; then
                agy-ide -r "''${created_files[@]}"
              elif command -v code >/dev/null 2>&1; then
                code -r "''${created_files[@]}"
              elif command -v antigravity >/dev/null 2>&1; then
                antigravity -r "''${created_files[@]}"
              elif [ -n "''${EDITOR:-}" ]; then
                "$EDITOR" "''${created_files[@]}"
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
