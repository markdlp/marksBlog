# marksBlog

My personal blog site hosted at [delaportas.se](https://delaportas.se/).

This repository hosts the source files for my site. It is built using [Hugo](https://gohugo.io/) (Extended) with the [Blowfish](https://blowfish.page/) theme, hosted via GitHub Pages, and proxied through Cloudflare.

---

## 🛠️ Tech Stack

- **Static Site Generator:** [Hugo](https://gohugo.io/) (Extended edition)
- **Theme:** [Blowfish](https://github.com/nunocoracao/blowfish) (managed as a Git submodule in `themes/blowfish`)
- **Development Environments:**
  - [Nix Flakes](https://nixos.wiki/wiki/Flakes) (isolated and reproducible shell)
  - [VS Code Dev Containers](https://code.visualstudio.com/docs/devcontainers/containers) / Docker
- **Tooling & Quality:** Node.js, [cSpell](https://cspell.org/) (code spell checker), VS Code tasks & debuggers
- **Hosting & CI/CD:** GitHub Actions -> GitHub Pages (`gh-pages` branch) -> Cloudflare CDN

---

## 📥 1. Pulling / Cloning the Repository

Because the site uses the Blowfish theme as a Git submodule in `themes/blowfish`, you must clone the repository recursively.

### Clone with Submodules (Recommended)

```bash
git clone --recurse-submodules https://github.com/markdlp/marksBlog.git
cd marksBlog
```

### If Already Cloned Without Submodules

If you cloned without the `--recurse-submodules` flag, initialize and fetch the submodule:

```bash
git submodule update --init --recursive
```

### Pulling and Updating Submodules

To pull the latest updates for both the repository and submodules:

```bash
git pull --recurse-submodules
# Or pull upstream changes for the theme submodule directly:
git submodule update --remote --merge
```

---

## ⚙️ 2. Environment Setup

Choose the setup method that best fits your workflow:

### Option A: Nix Flakes (Recommended for reproducible local dev)

A [`flake.nix`](./flake.nix) is provided to spin up an isolated development shell with Hugo Extended, Node.js, GitHub CLI (`gh`), and Microsoft Edge:

1. Ensure [Nix](https://nixos.org/) is installed with flakes enabled.
2. Enter the development shell:
   ```bash
   nix develop
   ```
   > [!NOTE]
   > The Nix shell configures `NPM_CONFIG_PREFIX` to `$PWD/.npm-global` so that any locally installed npm tools stay isolated within this repository.

### Option B: VS Code Dev Containers (Docker)

If you use VS Code and Docker, a ready-to-use container is defined in [`.devcontainer/`](./.devcontainer/):

1. Install the **Dev Containers** extension in VS Code.
2. Open the project folder in VS Code.
3. Click **Reopen in Container** when prompted (or open the Command Palette with `F1` and choose `Dev Containers: Reopen in Container`).
4. The container automatically installs Oh My Zsh, Powerlevel10k, development dependencies, Microsoft Edge, and recommended VS Code extensions.
5. Ports `1313` (Hugo web server) and `9222` (remote browser debugging) are forwarded automatically.

### Option C: Manual / Host Installation

If you prefer installing tools directly on your host system:

1. Install **Hugo Extended** (v0.141.0 or newer recommended):
   ```bash
   hugo version
   # Ensure the output contains '+extended'
   ```
2. (Optional) Install **Node.js** (v20+ or v24+) if you want to run cSpell or other npm-based utilities.

---

## 🚀 3. Running & Building

### Local Development Server (Live Preview)

Run the local Hugo development server with drafts and future posts enabled:

```bash
hugo server -D
```

Or with full options matching the VS Code configuration:

```bash
hugo server --buildDrafts --buildFuture --bind=0.0.0.0 --baseURL=http://localhost:1313 --port 1313
```

Navigate to [`http://localhost:1313`](http://localhost:1313) in your browser. Live reloading is enabled automatically.

#### Using VS Code Tasks
- Press `Ctrl+Shift+B` (or run `Tasks: Run Build Task`) to trigger the preconfigured **start server** task from [`.vscode/tasks.json`](./.vscode/tasks.json), which launches Hugo and opens your browser when the server is ready.

### Production Build

Generate the production-ready static assets into the `public/` directory:

```bash
hugo --gc --minify
```

- `--gc`: Runs garbage collection on unused cached assets.
- `--minify`: Minifies HTML, XML, CSS, and JS output for optimal load times.

---

## 🧪 4. Testing & Verification

Before submitting changes or pushing to `master`, run the following verification steps:

### 1. Build Verification
Confirm the static generation completes without errors:

```bash
hugo --gc --minify
```

### 2. Spell Checking
Run cSpell across all Markdown files to catch spelling errors against the project dictionary ([`cspell.config.yaml`](./cspell.config.yaml)):

```bash
npx cspell "**/*.md"
```

To whitelist domain-specific words or acronyms, add them to the `words` list in [`cspell.config.yaml`](./cspell.config.yaml).

### 3. Broken Link / Crawl Verification
While the local server is running (`http://localhost:1313`), crawl the site using `wget` to verify there are no broken links (404s):

```bash
wget --spider -r -nd -nv -l 5 http://localhost:1313
```

### 4. Browser Debugging (VS Code)
Under the **Run and Debug** view (`Ctrl+Shift+D`), use the configured profiles:
- **Launch Site (Host Browser):** Starts the Hugo server and launches your default browser.
- **Debug Edge (Headless):** Starts the Hugo server and launches a headless Microsoft Edge debugging session on port `9222`.

---

## 🚢 5. CI/CD & Deployment

Deployment is fully automated through [GitHub Actions](.github/workflows/gh-pages.yml):

- **Trigger:** Pushes to the `master` branch.
- **Workflow:**
  1. Checks out repository and submodules recursively.
  2. Sets up Hugo Extended (`latest`).
  3. Builds the site with `--gc --minify` and `HUGO_ENV=production`.
  4. Publishes `public/` to the `gh-pages` branch with the `cname: delaportas.se` setting.
- **DNS / CDN:** Cloudflare proxies requests to GitHub Pages with SSL/TLS encryption and caching.

---

The main purpose of this site is to publish blogs I write regarding topics most people don't find interesting and thus I find it difficult to express, to discuss, to understand further.

It is of course made with:
- ♥️
- ☕
