# dotfiles

Personal development environment configuration for macOS and GitHub Codespaces.

## What's Included

- **Shell:** Zsh with a custom prompt and zoxide directory navigation
- **Terminal:** Alacritty with Kanagawa color scheme
- **Editor:** Neovim with native package management
- **Multiplexer:** tmux with custom keybindings
- **Window Manager:** Rectangle
- **Tools:** fzf, ripgrep, bat, zoxide, and more
- **Copilot:** Custom Copilot CLI skills

## Installation

### macOS

```bash
# Clone the repository
git clone https://github.com/BrianGreenhill/dotfiles.git ~/work/briangreenhill/dotfiles
cd ~/work/briangreenhill/dotfiles

# Run the setup script
./setup.sh
```

**Prerequisites:** [Homebrew](https://brew.sh)

### GitHub Codespaces

**Automatic setup:**
1. Go to [Settings → Codespaces](https://github.com/settings/codespaces)
2. Enable "Automatically install dotfiles"
3. Select repository: `BrianGreenhill/dotfiles`

Your dotfiles will be installed automatically in every new Codespace.

## Structure

```
dotfiles/
├── alacritty/        # Alacritty terminal config
├── bin/              # Personal scripts
├── nvim/             # Neovim configuration
├── tmux/             # tmux configuration
├── zsh/              # Zsh shell configuration
├── gnupg/            # GnuPG smartcard config
├── copilot/          # Copilot CLI custom skills
├── install.sh        # Codespaces installer (auto-runs)
├── setup.sh          # macOS installer
└── Brewfile          # Homebrew packages
```

## Key Features

### Zsh
- Hostname and shortened path
- zoxide for smart directory jumping

Zsh stores history in `$XDG_STATE_HOME/zsh/history` (default
`~/.local/state/zsh/history`) and completion data in `~/.cache/zsh/.zcompdump`.
If no new history exists, the first shell copies the previous history and keeps
the original as a backup. Existing shells use their old history path until
restarted.

### Tmux
- **Prefix:** `Ctrl-a` (instead of `Ctrl-b`)
- **Vim-style navigation:** `prefix + h/j/k/l`
- **Splits open in current directory**
- **Status bar:** Session name, current directory, time
- **Kanagawa color scheme**

### Neovim
- No plugin manager — uses native packages (`pack/plugins/start/`)
- Kanagawa Dragon theme
- LSP via `vim.lsp.config` (nvim 0.11+)
- Treesitter syntax highlighting
- mini.completion (LSP completion)
- Fzf search integration

#### Neovim Plugins

Plugins are managed by a shell script, not a plugin manager.

```bash
~/.config/nvim/plugins.sh           # Install missing plugins
~/.config/nvim/plugins.sh update    # Update all plugins
```

To add a plugin, add `owner/repo` to the `plugins` array in `plugins.sh` and re-run it.

Plugins auto-install on first launch if the pack directory doesn't exist.

## Updating

### Manage Homebrew packages

From the repository root, use `brew bundle add --no-describe <formula>` or
`brew bundle remove <formula>` to change the curated Brewfile. Add `--cask`
when managing a cask. Removing an entry does not uninstall it. Install or update
the listed packages with:

```bash
cd ~/work/briangreenhill/dotfiles
brew bundle
```

### Update Neovim plugins
```bash
~/.config/nvim/plugins.sh update
```

### Update configs
Edit files in `~/work/briangreenhill/dotfiles` - changes are reflected immediately via symlinks.

## Tools Overview

Key tools installed:
- **CLI:** bat, fd, ripgrep, fzf, zoxide, tree, jq, yq
- **Dev:** neovim, tmux, git, gh, node, go
- **Apps:** Alacritty, OrbStack

## Testing

```bash
bash tests/installers.sh
bash tests/commit.sh
bash tests/zsh.sh
```

Tests use disposable homes and a temporary local Git remote; they don't download
packages or change your configuration.
