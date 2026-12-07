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
| `dot_claude/modify_settings.json` | `~/.claude/settings.json` | Claude Code settings, partly managed by a `modify_` script (see Gotchas) |
| `dot_local/bin/executable_winopen` | `~/.local/bin/winopen` | WSL: opens URLs/files with the Windows default browser; used as `$BROWSER` and by xdg-open |
| `dot_local/share/applications/winopen.desktop` | `~/.local/share/applications/winopen.desktop` | xdg handler entry for `winopen` |
| `dot_config/ccstatusline/settings.json` | `~/.config/ccstatusline/settings.json` | Claude Code statusline layout |
| `dot_config/private_secrets/create_private_envs` | `~/.config/secrets/envs` | Personal secret env vars (e.g. `GYMMGR_TOKEN`), sourced by `~/.zshrc`. Created once with empty values; filled locally, never committed |
| `.chezmoi.toml.tmpl` | `~/.config/chezmoi/chezmoi.toml` | Chezmoi config (`autoCommit = true`) |

**Installation scripts (run once):**
- `run_once_01-install-system-tools.sh` — zsh, Oh My Zsh, Starship, fzf, zoxide, uv, .NET SDK, Docker CE
- `run_once_02-install-agents.sh` — nvm, Node.js, Claude Code, OpenSpec, herdr + `herdr integration install claude`
- `run_once_03-generate-ssh-key.sh` — ed25519 SSH key, switches chezmoi remote to SSH
- `run_once_04-install-android-sdk.sh` — JDK 17, adb, Android SDK command-line tools
- `run_once_05-install-minio-client.sh` — MinIO Client `mc` to `~/.local/bin`, pinned GitHub release with sha256 check (`dl.min.io/client/mc/` returns 410)
- `run_once_06-register-gymmgr-mcp.sh` — registers the GrowX backend (`gymmgr`) MCP server at user scope; header is `Bearer ${GYMMGR_TOKEN}`, expanded by Claude Code at connect time
- `run_once_after_07-register-winopen.sh` — WSL only: `xdg-mime default winopen.desktop` for http/https/text/html (runs after files so the `.desktop` exists)

## Gotchas

- **Git identity switching:** `dot_gitconfig` uses `includeIf "gitdir:~/work/"` and `includeIf "gitdir:~/.config/bridgewell/"` to auto-switch to work email. No chezmoi templating needed.
- **Script idempotency:** Each step in `run_once_*.sh` must guard itself with its own condition — never use an early `exit 0` to skip the entire script.
- **`~/.claude/settings.json` is a `modify_` script, not a copy:** Claude Code rewrites the file itself (`/model`, `/plugin`, voice, autoMode), so `dot_claude/modify_settings.json` (Python, stdin → stdout) owns only part of it. `MANAGED` (env, permissions, hooks, statusLine, enabledPlugins, extraKnownMarketplaces) is enforced on every apply: objects deep-merge, so local-only keys such as a private plugin survive, while arrays are replaced, so `permissions.allow` is exactly the script's list. `DEFAULTS` (model, effortLevel, tui, …) are filled in only when missing. Everything else stays local. Output keeps Claude Code's key order and format, so an unchanged file round-trips byte-for-byte and `chezmoi status` stays clean. To change settings, edit the script; never `chezmoi add`/`re-add` the file (it would replace the script with a full copy). **Never put `autoMode` in the repo:** it lists internal hosts and credential paths, and this repo is public.
- **Opening links from WSL uses `winopen`, not `explorer.exe` or wslu:** `explorer.exe <url>` opens the Documents folder when the URL contains `=` (xdg-utils#242) and cannot resolve Linux paths; with a WSLg display, xdg-open prefers the x-scheme-handler (a Linux Chrome in WSL) over `$BROWSER`; wslu is no longer maintained. `winopen` calls `rundll32 url.dll,FileProtocolHandler` and turns local files into percent-encoded `file://wsl.localhost/...` URLs, because a quoted path with spaces reaches FileProtocolHandler with the quotes still on and fails. `~/.config/mimeapps.list` is not managed (Claude Code writes its own `claude-cli` handler there); `run_once_after_07` sets only the three entries it needs.
- **herdr hook is not chezmoi-managed:** `dot_claude/modify_settings.json` carries a `SessionStart` hook pointing at `~/.claude/hooks/herdr-agent-state.sh`, but herdr's `install.sh` only drops the binary — the hook comes from `herdr integration install claude`, which `run_once_02` now runs. Don't `chezmoi add` that hook script: its own header says herdr overwrites it on every integration update, so chezmoi would fight it on each version bump.
- **`.chezmoiignore`:** Repo-level `CLAUDE.md` and `README.md` are ignored — they won't be applied to home.
- **Secrets live in `~/.config/secrets/envs`, not in the repo:** it is a `create_` file, so chezmoi writes it only when missing and never overwrites the filled-in values. The flip side: adding a new variable to the source does **not** reach machines that already have the file — add the line to the live file by hand too. `~/.config/bridgewell/envs` belongs to bridgewell-claude-code (it rewrites the file and keeps `.bak` copies), so don't put personal variables there.
- **MCP headers can use `${VAR}` at user scope:** Claude Code expands it when connecting (verified 2026-12-04 with a header-logging test server), so tokens stay out of `~/.claude.json`. The variable must be in the environment Claude Code starts from.
- **Templates:** Only `.chezmoi.toml.tmpl` uses templates currently. To add machine-specific config, convert a file to `.tmpl` and use `{{- if eq .chezmoi.os "darwin" }}`.
