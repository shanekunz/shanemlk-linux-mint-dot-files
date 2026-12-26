# Dotfiles - Agent Documentation

This file provides context for coding agents (Claude Code, Codex, OpenCode) working in this dotfiles repository. It is `AGENTS.md` so every harness reads it; do not add a `CLAUDE.md`, because Claude Code then skips `AGENTS.md`.

## Purpose

This repository contains configuration files and automated installation scripts for setting up a complete Linux desktop environment based on i3 window manager. It uses GNU Stow for symlink management to deploy configs from this repo to the home directory.

**Note**: The default keyboard layout is Enthium via Kanata. Physical Win+Ctrl+Q toggles Enthium ↔ QWERTY with thumb remaps; Engrammer switching has been retired.

## Reproducibility Default

Assume requests to install software, configure the machine, or change the desktop environment should also be captured in this repository as a reproducible, idempotent dotfiles change. Do not make a machine-only change unless the user explicitly asks for one. If the intended scope is unclear, ask the user to confirm whether the change should be machine-only or reproducible.

## Quick Reference

Essential commands and files:
- **Deploy configs**: `./scripts/stow-dotfiles.sh`
- **Full install**: `./scripts/master-install.sh`
- **Main i3 config**: `i3/.config/i3/config`
- **Reload i3**: `Mod+Shift+R` (in i3) or `i3-msg reload`
- **View keybinds**: `Mod+Shift+/` (in i3)
- **⚠️ Always sync**: `keybinds.md` ↔ `i3/config` when changing keybinds

## Structure

```
dotfiles/
├── scripts/           # Installation scripts
│   ├── install-*.sh  # Individual package installers
│   ├── master-install.sh  # Orchestrates all installations
│   └── stow-dotfiles.sh   # Deploys configs via stow
├── i3/               # i3 window manager configs
├── nvim/             # Neovim/LazyVim configs
├── picom/            # Compositor configs
├── flameshot/        # Screenshot tool configs
├── ghostty/          # Terminal emulator configs
├── rofi/             # App launcher configs
└── [other config dirs]/
```

## Installation System Architecture

The installation system uses a **layered architecture** to avoid redundancy:

```
┌─────────────────────────────────────────────┐
│ bootstrap.sh (Fresh Install Orchestrator)   │
│  1. Check git prerequisite                  │
│  2. Call master-install.sh                  │
│  3. Deploy dotfiles with stow               │
│  4. Run install-webapps.sh                  │
│  5. Post-install notes                      │
└─────────────────────────────────────────────┘
                    │
                    ├─ calls ─────────────────┐
                    │                          │
                    ▼                          ▼
┌──────────────────────────────┐   ┌──────────────────────┐
│ master-install.sh            │   │ stow-dotfiles.sh     │
│ (Package Installation Only)  │   │ (Config Deployment)  │
│  • Core System               │   └──────────────────────┘
│  • Window Manager Stack      │              │
│  • Development Tools         │              └─ deploys ─┐
│  • Browsers                  │                           │
│  • Communication             │                           ▼
│  • Productivity              │              ┌──────────────────────┐
│  • Media & Gaming            │              │ install-webapps.sh   │
│  • Networking                │              │ (Needs webapp script │
│  • Utilities                 │              │  from stow first)    │
│  • Custom Builds             │              └──────────────────────┘
└──────────────────────────────┘
                    │
                    └─ calls ───────┐
                                    │
                                    ▼
                    ┌─────────────────────────────┐
                    │ install-*.sh (52 scripts)   │
                    │ • Idempotent                │
                    │ • Check before install      │
                    │ • Self-contained            │
                    └─────────────────────────────┘
```

### Key Principles

1. **No Duplication**: bootstrap.sh calls master-install.sh rather than duplicating package lists
2. **Separation of Concerns**:
   - `install-*.sh` = Individual package installation
   - `master-install.sh` = Orchestrates all package installations
   - `bootstrap.sh` = Complete system setup (packages + dotfiles)
   - `stow-dotfiles.sh` = Dotfiles deployment only
3. **Idempotency**: All scripts safe to run multiple times
4. **Modularity**: Can run individual install scripts, master-install.sh, or full bootstrap

### Individual Install Scripts (`install-*.sh`)

Each script follows a consistent pattern:
1. Check if tool is already installed (exit early if yes)
2. Install via package manager (apt, flatpak, git clone, etc.)
3. Perform any post-install setup (symlinks, config, etc.)

All 52 scripts are **idempotent** - safe to run multiple times.

### Master Install Script

`scripts/master-install.sh` installs ALL packages in logical groups:
- Core System (essentials, stow, flatpak)
- Window Manager Stack (i3, rofi, picom, etc.)
- Development Tools (git, neovim, vscode, mise, etc.)
- Browsers (firefox, chromium, edge)
- Communication (discord, zoom, signal, whatsie)
- Productivity (obsidian, todoist, teams, etc.)
- Media & Gaming (obs, steam, retroarch, sunshine)
- Networking (tailscale)
- Utilities (nerd-font, localsend, webapp-script)
- Custom Builds (obsbot)

**Does NOT**: Deploy dotfiles or run install-webapps.sh (see notes below)

### Bootstrap Script

`bootstrap.sh` is the **orchestrator** for fresh installations:
1. Checks git is installed (prerequisite)
2. **Calls master-install.sh** to install all packages
3. Deploys dotfiles via stow (with automatic backup)
4. Runs install-webapps.sh (now that webapp script is deployed)
5. Shows post-install instructions

**Usage**: `./bootstrap.sh` (one command for complete setup)

## Key Configuration Files

### i3 Window Manager
- **Config**: `i3/.config/i3/config`
- **Keybinds Help**: `i3/.config/i3/keybinds.md` - **MUST be kept in sync with config changes**

### Workflow
When adding/changing i3 keybinds or features:
1. Update `i3/.config/i3/config`
2. **Always update** `i3/.config/i3/keybinds.md` documentation
3. The help file is displayed in-app with `Mod+Shift+/`

### Other Important Docs
- **Main README**: `README.md` - General overview and setup instructions
- **This File**: `AGENTS.md` - Agent context for every coding harness

### Secrets Management
- **Template**: `home-scripts/.secrets.template` - API keys template (tracked)
- **User file**: `~/.secrets` - Actual API keys (NOT tracked, user creates from template)
- **Bashrc**: Sources `~/.secrets` automatically
- Keys: JIRA_API_TOKEN, LINEAR_API_KEY, OPENAI_API_KEY, BRAVE_API_KEY, etc.

### AI Coding Harnesses (Claude Code, Codex, OpenCode)
All three harnesses share one set of global skills. Codex is the primary OpenAI harness; OpenCode stays supported but has an unfixed stalled-stream bug.
- **Global skills**: canonical copies live in `agents/.agents/skills/<name>/SKILL.md` and stow to `~/.agents/skills` (Codex user scope). `claude/.claude/skills/<name>` is a relative symlink to the same folder for Claude Code; OpenCode reads `~/.claude/skills`.
- **Which skills live here**: a skill belongs here when its instructions apply to any repository, such as `pr`, `frontend-design`, or the Mobbin skills. A skill that carries one project's rules (approval gates, trackers, deploy steps) stays in that project's `.agents/skills/`. Never install the same skill name in both places: harnesses either list it twice or pick one silently.
- **Add a global skill**: create `agents/.agents/skills/<name>/SKILL.md`, add `ln -s ../../../agents/.agents/skills/<name> claude/.claude/skills/<name>`, record it in `agents/skill-sources.json` (`custom`, or `upstream` with source, path, and revision), then `stow -t ~ agents claude`. Prefix a third-party skill's name when it is generic (Mobbin's `search` is installed as `mobbin-search`).
- **Check the catalog**: `python3 scripts/check-agent-skills.py --live` fails on a missing provenance entry, a frontmatter name that does not match its folder, or a missing Claude or stow link.
- **Update an upstream skill**: clone the source into a temporary directory. Diff the recorded revision against the new one, then diff the recorded revision against the installed copy, so upstream changes and deliberate local changes stay separate. Apply upstream changes, reapply the `modifications` listed in `agents/skill-sources.json`, set the new revision, and run the check. Updating changes reviewed content; `stow` only refreshes links. Culinary Commander's repo skills follow the same three-way procedure through its `codebase-maintenance` skill.
- **MCP servers**: project MCP servers belong in each repository's `.mcp.json`, `.codex/config.toml`, and `opencode.json`. User-level entries here are only for servers you want in every project (currently PostHog in all three harnesses, plus Linear and Context7 in Codex). A user entry with the same name as a project entry is overridden by the project, not duplicated.
- **Artifact tool**: `enableArtifact: false` in `claude/.claude/settings.json` turns off the claude.ai Artifact tool. Its definition alone cost about 12k tokens of every session (35.1k to 23.2k at startup, measured Nov 16, 2026), no session had ever called it, and T3 Code previews cover HTML sketches. Delete the line to bring it back.
- **Claude account sync**: `claude/.claude/settings.json` sets `syncClaudeAiPlugins` and `syncClaudeAiSkills` to `false`, so plugins and skills enabled on the claude.ai account (the data, design, engineering, product-management, and productivity bundles, plus the document skills) stay in claude.ai and do not load into Claude Code. Set them back to `true` to load them again. claude.ai connectors are separate; repositories block the ones they do not need with `deniedMcpServers`.
- **Prefer skills over slash commands**: skills work in every harness, and Codex has no custom commands. Keep a skill user-invoked only when running it unprompted would be wrong.
- **`~/.claude/skills` must stay a real directory** because Claude Code keeps its own `synced/` folder there, so stow links each skill individually.
- **Codex config**: `codex/.codex/config.toml` stows to `~/.codex/config.toml`. Codex writes through the symlink when it saves trust prompts or app settings, so expect some churn in this file. Keep secrets out of it: the Context7 MCP reads its key from `~/.config/context7/api-key` (untracked, shared with OpenCode).
- **Codex hooks**: `~/.codex/hooks.json` and `~/.codex/herdr-agent-state.sh` are managed by herdr and are not tracked here. Codex trusts each hook by its position (`hooks.state` in `config.toml`), so re-check trust after reordering hooks.
- **Claude Code**: `claude/.claude/` holds `settings.json`, `agents/`, `commands/` (OpenSpec only), and the skill symlinks. Enabled plugins: TypeScript LSP, and Anthropic's `document-skills` (pdf, xlsx, docx, pptx; from the `anthropic-agent-skills` marketplace, `anthropics/skills`), which matches Codex's PDF and spreadsheet plugins. They stay a Claude plugin rather than catalog copies because Codex already has its own document plugins, so a shared copy would load twice there. The Context7, Linear, and frontend-design plugins are off because claude.ai connectors, project `.mcp.json` files, and this catalog already provide them.
- **OpenCode**: `opencode-common/` plus `opencode-linux/` or `opencode-wsl/` per host. Its `skill-tracker` plugin and `skill-audit`/`skill-verify` commands are OpenCode-only.
- **Project agents** (subagents) belong in each repository, not here. culinary-commander generates Claude Code, Codex, and OpenCode agent files from `.agents/roles/` with `pnpm agents:sync`.

### Utility Scripts (not install scripts)
These scripts are for system maintenance, not package installation:
- `scripts/backup-system-state.sh` - Backup OpenClaw, HomeAssistant, secrets (encrypted)
- `scripts/setup-homeassistant.sh` - Create HomeAssistant + Matter Docker containers
- `scripts/setup-firewall-peanut.sh` - Firewall for peanut only; keep its rules and the table in `FIREWALL.md` in sync
- `scripts/fix-keyring.sh` - Fix GNOME keyring password prompts on i3

## Important Notes

### Script Architecture Rules

⚠️ **CRITICAL - Avoid Redundancy:**
- **NEVER** duplicate the list of install scripts between bootstrap.sh and master-install.sh
- bootstrap.sh should **CALL** master-install.sh, not replicate its functionality
- Only maintain the package list in ONE place: master-install.sh
- bootstrap.sh is an orchestrator, not a package installer

### Why This Matters

Previously, bootstrap.sh and master-install.sh both contained duplicate lists of all 52 install scripts. This caused:
- Maintenance burden (updating two files for every new package)
- Sync issues (scripts could get out of sync)
- Confusion about which file is the "source of truth"

**Current Architecture** (correct):
- `master-install.sh` = Source of truth for all package installations
- `bootstrap.sh` = Calls master-install.sh + adds dotfiles deployment
- No duplication, clear separation of concerns

### Package Installation Dependency Order

**Important**: `install-webapps.sh` requires the webapp script to be deployed first:
1. master-install.sh runs `install-webapp-script.sh` (deploys to ~/.local/bin via stow)
2. Dotfiles must be stowed for the script to be available
3. Then `install-webapps.sh` can use the webapp command

This is why:
- master-install.sh mentions webapps but doesn't run it (user must stow first)
- bootstrap.sh can run it automatically (stows in Phase 2, webapps in Phase 3)

## Common Tasks

### Adding a New Package

1. Create `scripts/install-<package>.sh` following the pattern:
   ```bash
   #!/bin/bash
   set -e
   # Check if installed
   # Install if needed
   # Post-install setup
   ```

2. Make it executable: `chmod +x scripts/install-<package>.sh`

3. Add **ONLY** to appropriate section in `scripts/master-install.sh`
   - **Do NOT** add to bootstrap.sh (it calls master-install.sh automatically)
   - Choose the right category: Core System, Window Manager, Development Tools, etc.
   - Use `run_script "install-<package>.sh"`

4. If it has keybinds, update both:
   - `i3/.config/i3/config`
   - `i3/.config/i3/keybinds.md`

5. Test both paths:
   - `./scripts/install-<package>.sh` (individual install)
   - `./scripts/master-install.sh` (includes your new script)
   - `./bootstrap.sh` (full system setup - automatically includes via master-install.sh)

### Modifying i3 Keybinds

**Always update both files:**
- `i3/.config/i3/config` - Actual keybind
- `i3/.config/i3/keybinds.md` - User documentation

The help file is shown with `Mod+Shift+/` - users rely on it being accurate.

### Testing Configuration Changes

**i3 changes:**
- Reload config: `Mod+Shift+R` or `i3-msg reload`
- Restart i3: `Mod+Shift+E` then select restart
- Check syntax: `i3-msg -t get_config` (returns current config if valid)

**Stow deployments:**
- Verify symlinks: `ls -la ~/<target>` to check if it points to dotfiles repo
- Re-stow: `cd ~/dotfiles && stow -R <package>` (restow to fix conflicts)
- Unstow: `cd ~/dotfiles && stow -D <package>` (remove symlinks)

## Technology Stack

- **OS**: Linux Mint / Ubuntu-based
- **Display Server**: X11
- **Window Manager**: i3
- **Compositor**: picom
- **Terminal**: Ghostty
- **Editor**: Neovim (LazyVim)
- **Launcher**: Rofi
- **Screenshots**: Flameshot
- **Screen Recording**: VokoscreenNG
- **Voice Input**: Handy (local speech-to-text dictation)
- **Config Management**: GNU Stow

## Important Notes

- All install scripts check for existing installations before installing
- The dotfiles use **Stow** for deployment (symlinks from repo to home)
- Mod key = Windows key (Mod4)
- The system is designed for HiDPI displays (150% scaling)

### Working with Claude Code

**Sudo Commands**: Claude Code cannot execute sudo commands via tool calls. When sudo is required:
1. Claude must stop and ask the user to run the command manually
2. Claude should provide the exact command in plain text for the user to copy
3. User will run the command in their terminal
4. Claude can continue after user confirms execution

## Maintenance Reminders

⚠️ **When making changes:**
- Keep `keybinds.md` in sync with `i3/config`
- Keep `kanata/.config/kanata/kanata.kbd` in sync with `kanata/docs/` diagrams
- Test install scripts for idempotency
- Update `README.md` if adding major new features
- Commit related changes together with clear messages
