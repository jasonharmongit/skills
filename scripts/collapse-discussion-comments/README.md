# collapse-discussion-comments

Shell helper that wraps every PR **issue discussion** comment (not inline review comments) in a single `<details>` block. The first non-empty line stays visible after skipping leading HTML comments (for example `<!-- greptile_summary -->`) and peeling one outer bot `<details>` wrapper when present. Comments that already contain `<!-- cdc:v1 -->` (or legacy `<!-- cbc:v1 -->`) are skipped.

Repo: [jasonharmongit/skills](https://github.com/jasonharmongit/skills)

## Prerequisites

- [GitHub CLI](https://cli.github.com/) (`gh`), authenticated for the target repo
- `jq`

## Install as `cdc`

From your machine (repo default branch is `main`; adjust the URL if you use another branch):

```bash
mkdir -p ~/bin
curl -fsSL "https://raw.githubusercontent.com/jasonharmongit/skills/main/scripts/collapse-discussion-comments/collapse-discussion-comments.sh" -o ~/bin/cdc
chmod +x ~/bin/cdc
```

- **`mkdir -p ~/bin`** - Ensures a personal bin directory exists (`-p` avoids errors if it already exists).
- **`curl -fsSL ... -o ~/bin/cdc`** - Downloads the raw script from GitHub (`-f` fails on HTTP errors, `-sS` hides progress but shows errors, `-L` follows redirects) and saves it as `cdc`.
- **`chmod +x ~/bin/cdc`** - Marks the file executable.

If `which cdc` fails after that, `~/bin` is probably not on your `PATH` (macOS does not add it by default). Add to `~/.zshrc`, for example:

```bash
export PATH="$HOME/bin:$PATH"
```

Then `source ~/.zshrc` or open a new terminal.

## Usage

Run from a **git checkout inside the target repo** (so `gh repo view` resolves `owner/name`). The PR to edit is chosen in one of two ways:

1. **Default** - use the PR linked to the **current branch** (`gh pr view`):

```bash
cdc
```

2. **Explicit PR** - pass the PR number as the only argument when the branch is not linked to a PR, or you want a different PR in the same repo:

```bash
cdc 42
```