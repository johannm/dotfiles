# dotfiles

My macOS terminal setup: Ghostty + tmux + zsh + starship + Neovim, all themed with Catppuccin (Latte in light mode, Mocha in dark mode, switching with the macOS appearance).

## What's here

| Repo path | Linked to | What it is |
|---|---|---|
| `zsh/zshrc`, `zsh/zprofile` | `~/.zshrc`, `~/.zprofile` | History, completion, eza aliases, starship, autosuggestions and syntax highlighting |
| `config/starship.toml` | `~/.config/starship.toml` | Prompt |
| `config/ghostty/` | `~/.config/ghostty/` | Terminal: font size, Catppuccin light/dark, Option as Alt |
| `config/tmux/` | `~/.config/tmux/` | Prefix `Ctrl-j`, status bar at the top, live light/dark switching, `Alt-h/j/k/l` across tmux panes and nvim splits |
| `config/nvim/` | `~/.config/nvim/` | Neovim 0.12+ with built-in `vim.pack`, LSP, treesitter, fzf-lua, gitsigns, which-key |
| `git/gitconfig` | `~/.gitconfig` | Name; includes `~/.gitconfig.local` for the per-machine email |
| `claude/CLAUDE.md` | `~/.claude/CLAUDE.md` | Global instructions for Claude Code |
| `Brewfile` | | Command-line tools, language servers and Ghostty |

## Setting up a new Mac

1. Install [Homebrew](https://brew.sh).
2. Clone and install:

   ```sh
   mkdir -p ~/workspace && git clone https://github.com/johannm/dotfiles.git ~/workspace/dotfiles
   ~/workspace/dotfiles/install.sh --brew
   ```

   `install.sh` symlinks each file into place. Anything already there is moved to `~/.dotfiles-backup/<timestamp>/` first, and it's safe to run again. Without `--brew` it only creates the links.
3. Open a new Ghostty window. Neovim installs its plugins on first start.

## Per-machine settings

These files are not in the repo:

- `~/.gitconfig.local`: git email. `install.sh` creates it, copying the email from an existing `~/.gitconfig` or asking for one.
- `~/.zshrc.local`: anything machine-specific, such as work aliases, `PATH` entries or environment variables. Sourced at the end of `.zshrc` if it exists.

`claude/CLAUDE.md` mentions the `attribution` setting in `~/.claude/settings.json`. That file isn't synced, so set it on a new machine too.

## Editing

The files in your home folder are symlinks into this repo, so edit either location, then commit and push from here.
