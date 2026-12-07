#!/usr/bin/env bash
# Symlink these dotfiles into place. Safe to re-run.
# Anything already at a target path is moved to ~/.dotfiles-backup/<timestamp>/ first.
#
#   ./install.sh          link files
#   ./install.sh --brew   also install the Brewfile packages
set -euo pipefail

DOTFILES="$(cd "$(dirname "$0")" && pwd)"
BACKUP="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"

# repo path -> target path
LINKS=(
  "zsh/zshrc               .zshrc"
  "zsh/zprofile            .zprofile"
  "git/gitconfig           .gitconfig"
  "config/starship.toml    .config/starship.toml"
  "config/ghostty          .config/ghostty"
  "config/tmux             .config/tmux"
  "config/nvim             .config/nvim"
  "claude/CLAUDE.md        .claude/CLAUDE.md"
  "claude/settings.json     .claude/settings.json"
)

link() {
  local src="$DOTFILES/$1" dst="$HOME/$2"
  if [[ -L "$dst" && "$(readlink "$dst")" == "$src" ]]; then
    echo "ok       ~/$2"
    return
  fi
  if [[ -e "$dst" || -L "$dst" ]]; then
    mkdir -p "$BACKUP/$(dirname "$2")"
    mv "$dst" "$BACKUP/$2"
    echo "backup   ~/$2 -> $BACKUP/$2"
  fi
  mkdir -p "$(dirname "$dst")"
  ln -s "$src" "$dst"
  echo "linked   ~/$2"
}

if [[ "${1:-}" == "--brew" ]]; then
  command -v brew >/dev/null || { echo "Install Homebrew first: https://brew.sh" >&2; exit 1; }
  brew bundle --file "$DOTFILES/Brewfile"
fi

for entry in "${LINKS[@]}"; do
  # shellcheck disable=SC2086
  link $entry
done

# Per-machine git identity, kept out of the repo
if [[ ! -f "$HOME/.gitconfig.local" ]]; then
  email="$(git config --file "$BACKUP/.gitconfig" user.email 2>/dev/null || true)"
  if [[ -z "$email" ]]; then
    read -r -p "Git email for this machine: " email
  fi
  printf '[user]\n\temail = %s\n' "$email" > "$HOME/.gitconfig.local"
  echo "created  ~/.gitconfig.local"
fi

echo "Done. Open a new shell to pick up the changes."
