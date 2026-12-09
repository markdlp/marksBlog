# marksBlog

My personal blog site hosted at [delaportas.se](https://delaportas.se/).

This repository hosts the source files for my site. It is built using [Hugo](https://gohugo.io/) with the [Blowfish](https://blowfish.page/) theme, packaged and isolated with [Nix Flakes](https://nixos.wiki/wiki/Flakes), deployed via GitHub Actions Pages, and proxied through Cloudflare.

---

## 🛠️ Tech Stack

- **Static Site Generator:** [Hugo](https://gohugo.io/) (pinned in [`flake.lock`](./flake.lock))
- **Theme:** [Blowfish](https://github.com/nunocoracao/blowfish) (pinned as a Nix flake input in [`flake.nix`](./flake.nix))
- **Packaging & Environment:** [Nix Flakes](https://nixos.wiki/wiki/Flakes) (`devShell`, reproducible `nix build`, `nix run` apps, and `nix flake check`)
- **Tooling & Quality:** Node.js, [cSpell](https://cspell.org/) (spell checker), [lychee](https://lychee.cli.rs/) (offline internal link checker), Antigravity IDE / VS Code tasks
- **Hosting & CI/CD:** GitHub Actions (Nix) -> GitHub Pages -> Cloudflare CDN

---

## 📥 1. Cloning the Repository

All dependencies — including the Blowfish theme — are managed by Nix, so no Git submodules are required:

```bash
git clone https://github.com/markdlp/marksBlog.git
cd marksBlog
```

---

## ⚙️ 2. Environment Setup

Ensure [Nix](https://nixos.org/) is installed with flakes enabled.

### Quick Start (Zero-Setup Commands)

You can run the site, build it, or run all checks directly without entering a shell first:

```bash
nix run                         # Start the local Hugo server on http://localhost:1313 (alias: nix run .#serve)
nix run .#new-post -- "Title"   # Create a new dated post bundle with full Blowfish frontmatter
nix build                       # Build the minified production site into ./result
nix flake check                 # Run production build, cSpell, and internal link checks
```

### Interactive Development Shell

For interactive CLI work (e.g., `hugo new`, `cspell`, `node`, `gh`), enter the isolated Nix shell:

```bash
nix develop
```

> [!NOTE]
> The Nix shell exports `HUGO_THEMESDIR` pointing to the pinned Blowfish theme in the Nix store and sets `NPM_CONFIG_PREFIX` to `$PWD/.cache/npm-global` so local npm tools stay isolated from your host.

### Updating Dependencies

To update Hugo, Node.js, and tooling from `nixpkgs`:

```bash
nix flake update nixpkgs
```

To upgrade Blowfish, bump the tag in [`flake.nix`](./flake.nix) and run:

```bash
nix flake update blowfish
```

---

## 🚀 3. Running & Building

### Local Development Server (Live Preview)

Start the local Hugo server with drafts, future posts, and live reload enabled:

```bash
nix run .#serve
# Or inside `nix develop`:
hugo server -D
```

Navigate to [`http://localhost:1313`](http://localhost:1313) in your browser.

### Antigravity IDE / VS Code Integration

Preconfigured tasks in [`.vscode/tasks.json`](./.vscode/tasks.json) wrap Nix directly so they work out of the box without `direnv` or global host installs:

- **`Ctrl+Shift+B` — `Serve Site (Host Browser)`:** Starts `nix run .#serve` and opens `http://localhost:1313` in your default host browser once Hugo is ready.
- **`Tasks: Run Build Task` -> `Serve Site (IDE Simple Browser)`:** Starts `nix run .#serve` and opens `http://localhost:1313` in an integrated IDE Simple Browser tab.
- **`Tasks: Run Task` -> `New Post`:** Prompts for a post title, creates the dated bundle, and opens `index.md` directly in the editor.
- **`Tasks: Run Build Task` -> `Build Production Site (nix build)`:** Builds the production site into `./result`.
- **`Tasks: Run Test Task` -> `Run All Checks (nix flake check)`:** Runs the full build, spellcheck, and link check suite.

### Creating a New Post

Pass a title to the `new-post` Nix app — it generates a date-prefixed bundle at `content/posts/[<subdir>/]YYYY-MM-DD-<slug>/index[.el].md` with clean URLs and full Blowfish frontmatter from [`archetypes/default.md`](./archetypes/default.md) (or another archetype via `--kind`):

```bash
# Standalone English post -> content/posts/YYYY-MM-DD-my-first-take-on-ai/index.md
nix run .#new-post -- "My First Take on AI"

# Bilingual post (EN + EL sharing the same bundle assets)
nix run .#new-post -- --bilingual "My Bilingual Post"

# Next entry in any series (auto-sets series_order and groups under content/posts/<series-slug>/)
nix run .#new-post -- --series "Reclaiming the City" --bilingual --kind media "Part 3 Title"
```

If you omit the title, it prompts interactively. Optional flags:

- `-l, --lang <en|el|both>`: Choose which language file(s) to create (`en` -> `index.md`, `el` -> `index.el.md`, `both` -> both; default: `en`).
- `-b, --bilingual`: Shorthand for `--lang both`.
- `--el-title <title>`: Set the Greek title in `index.el.md` (defaults to the main title).
- `--series <name>`: Set `series: ["<name>"]`, auto-increment `series_order` across existing posts, and group under `content/posts/<series-slug>/` unless `--dir` or `--flat` is passed.
- `--el-series <name>`: Set a localized Greek series name in `index.el.md` (defaults to `--series`).
- `--series-order <N>`: Override the auto-calculated `series_order`.
- `--dir <subdir>`: Place the bundle inside `content/posts/<subdir>/` (works for both standalone and series posts).
- `--flat`: Keep the bundle directly under `content/posts/` even when `--series` is set.
- `-k, --kind <archetype>`: Use a specific archetype under `archetypes/` (e.g., `media` for Blowfish photo/video/diagram starters).
- `-i, --image <path>`: Copy a custom image into the bundle as `featured.<ext>` (otherwise the site-wide `defaultFeaturedImage` fallback is used).
- `-s, --slug <slug>`: Override the generated URL slug.
- `-d, --date <YYYY-MM-DD>`: Override the folder date prefix and frontmatter date.
- `-o, --open` / `--no-open`: Control opening created file(s) in your IDE/editor (opens automatically in VS Code / Antigravity IDE terminals).

You can also create a post directly from the IDE via **`Tasks: Run Task` -> `New Post`**, **`New Bilingual Post (EN + EL)`**, or **`New Series Post`**, or manually inside `nix develop` with `hugo new content posts/YYYY-MM-DD-my-post/index.md`.

New posts start with `draft: true` so they appear in the local dev server (`nix run .#serve`) but stay hidden from production until you set `draft: false`. Bilingual bundles store `index.md` (English, served at `/posts/...`) and `index.el.md` (Greek, served at `/el/posts/...`) in the same folder so both translations share bundled images automatically.

### Production Build

Generate the reproducible, minified static site into `./result`:

```bash
nix build
```

---

## 🧪 4. Testing & Verification

Before pushing changes or opening a pull request, run the full hermetic check suite:

```bash
nix flake check -L
```

This runs three checks inside the Nix sandbox:

1. **Production Build (`checks.site`):** Verifies `hugo --gc --minify` completes cleanly.
2. **Spell Checking (`checks.cspell`):** Runs `cspell` across all Markdown files using [`cspell.config.yaml`](./cspell.config.yaml). You can also run it standalone with `nix run .#spellcheck`.
3. **Internal Link Check (`checks.links`):** Runs `lychee --offline` over the built site to catch missing assets or broken internal links. You can also run it standalone with `nix run .#linkcheck`.

To whitelist domain-specific words or acronyms, add them to the `words` list in [`cspell.config.yaml`](./cspell.config.yaml).

---

## 🚢 5. CI/CD & Deployment

CI and deployment are automated through [GitHub Actions](.github/workflows/gh-pages.yml):

- **Triggers:** Pull requests targeting `master`, pushes to `master`, and manual `workflow_dispatch`.
- **Workflow:**
  1. Installs Nix (`DeterminateSystems/determinate-nix-action`) with GitHub Actions caching (`DeterminateSystems/magic-nix-cache-action`).
  2. Runs `nix flake check -L` (build, cSpell, and internal link check) — gating deployment on `master`.
  3. Builds the production site via `nix build -L`.
  4. On `master` (or manual dispatch), publishes the site via official GitHub Actions Pages (`actions/upload-pages-artifact` + `actions/deploy-pages`).
- **Pages & DNS:** Configure **Settings -> Pages -> Source** to **GitHub Actions** with custom domain `delaportas.se`; Cloudflare proxies requests with SSL/TLS and caching.

---

The main purpose of this site is to publish blogs I write regarding topics most people don't find interesting and thus I find it difficult to express, to discuss, to understand further.

It is of course made with:
- ♥️
- ☕
