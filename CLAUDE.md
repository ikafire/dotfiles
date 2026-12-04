# Dotfiles (chezmoi)

Personal dotfiles managed with chezmoi. Maps source files to `$HOME` using naming conventions: `dot_*` → `.` prefix, `run_once_*.sh` → one-time scripts, `.tmpl` → Go templates.

## Workflow

**Always commit and push after making changes.** After any file edits, stage the changes, commit with a descriptive message, and push to the remote. Do not wait for the user to ask.

## Commands

| Command | Description |
|---------|-------------|
| `chezmoi apply` | Apply all dotfiles to home directory |
| `chezmoi diff` | Preview changes before applying |
| `chezmoi managed` | List all managed files |
| `chezmoi add ~/.some_file` | Add a new file to be managed |
| `chezmoi update` | Pull from remote and apply |

## Managed Files

| Source | Target | Purpose |
|--------|--------|---------|
| `dot_zshrc` | `~/.zshrc` | Zsh + Oh My Zsh, Starship, fzf, zoxide |
| `dot_gitconfig` | `~/.gitconfig` | Global git config with conditional work/bridgewell includes |
| `dot_config/git/ignore` | `~/.config/git/ignore` | Global gitignore |
| `dot_config/bridgewell/dot_gitconfig` | `~/.config/bridgewell/.gitconfig` | Work identity for `~/.config/bridgewell/` repos |
| `dot_oh-my-zsh/custom/alias.zsh` | `~/.oh-my-zsh/custom/alias.zsh` | Custom shell aliases |
| `work/dot_gitconfig` | `~/work/.gitconfig` | Work identity for `~/work/` repos |
| `dot_claude/CLAUDE.md` | `~/.claude/CLAUDE.md` | Claude Code global instructions |
| `dot_claude/settings.json` | `~/.claude/settings.json` | Claude Code settings (permissions, model, plugins) |
| `dot_config/ccstatusline/settings.json` | `~/.config/ccstatusline/settings.json` | Claude Code statusline layout |
| `dot_config/private_secrets/create_private_envs` | `~/.config/secrets/envs` | Personal secret env vars (e.g. `GYMMGR_TOKEN`), sourced by `~/.zshrc`. Created once with empty values; filled locally, never committed |
| `.chezmoi.toml.tmpl` | `~/.config/chezmoi/chezmoi.toml` | Chezmoi config (`autoCommit = true`) |

**Installation scripts (run once):**
- `run_once_01-install-system-tools.sh` — zsh, Oh My Zsh, Starship, fzf, zoxide, uv, .NET SDK, Docker CE
- `run_once_02-install-agents.sh` — nvm, Node.js, Claude Code, OpenSpec, herdr + `herdr integration install claude`, Crawl4AI MCP
- `run_once_03-generate-ssh-key.sh` — ed25519 SSH key, switches chezmoi remote to SSH
- `run_once_04-install-android-sdk.sh` — JDK 17, adb, Android SDK command-line tools
- `run_once_05-install-minio-client.sh` — MinIO Client `mc` to `~/.local/bin`, pinned GitHub release with sha256 check (`dl.min.io/client/mc/` returns 410)
- `run_once_06-register-gymmgr-mcp.sh` — registers the GrowX backend (`gymmgr`) MCP server at user scope; header is `Bearer ${GYMMGR_TOKEN}`, expanded by Claude Code at connect time

## Gotchas

- **Git identity switching:** `dot_gitconfig` uses `includeIf "gitdir:~/work/"` and `includeIf "gitdir:~/.config/bridgewell/"` to auto-switch to work email. No chezmoi templating needed.
- **Script idempotency:** Each step in `run_once_*.sh` must guard itself with its own condition — never use an early `exit 0` to skip the entire script.
- **herdr hook is not chezmoi-managed:** `dot_claude/settings.json` carries a `SessionStart` hook pointing at `~/.claude/hooks/herdr-agent-state.sh`, but herdr's `install.sh` only drops the binary — the hook comes from `herdr integration install claude`, which `run_once_02` now runs. Don't `chezmoi add` that hook script: its own header says herdr overwrites it on every integration update, so chezmoi would fight it on each version bump.
- **`.chezmoiignore`:** Repo-level `CLAUDE.md` and `README.md` are ignored — they won't be applied to home.
- **Secrets live in `~/.config/secrets/envs`, not in the repo:** it is a `create_` file, so chezmoi writes it only when missing and never overwrites the filled-in values. The flip side: adding a new variable to the source does **not** reach machines that already have the file — add the line to the live file by hand too. `~/.config/bridgewell/envs` belongs to bridgewell-claude-code (it rewrites the file and keeps `.bak` copies), so don't put personal variables there.
- **MCP headers can use `${VAR}` at user scope:** Claude Code expands it when connecting (verified 2026-12-04 with a header-logging test server), so tokens stay out of `~/.claude.json`. The variable must be in the environment Claude Code starts from.
- **Templates:** Only `.chezmoi.toml.tmpl` uses templates currently. To add machine-specific config, convert a file to `.tmpl` and use `{{- if eq .chezmoi.os "darwin" }}`.
