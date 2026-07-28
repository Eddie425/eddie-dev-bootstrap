#!/usr/bin/env bash

set -Eeuo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_ROOT="$HOME/.eddie-dev-bootstrap-backups"
BACKUP_DIR=""

log() {
  printf '\n%s\n' "$1"
}

die() {
  printf 'Error: %s\n' "$1" >&2
  exit 1
}

ensure_macos() {
  [[ "$(uname -s)" == "Darwin" ]] || die "This bootstrap currently supports macOS only."
}

ensure_command_line_tools() {
  if xcode-select -p >/dev/null 2>&1; then
    return
  fi

  log "🛠  Apple Command Line Tools are required."
  xcode-select --install >/dev/null 2>&1 || true
  cat <<'EOF'
Finish the installation in the macOS dialog, then run this bootstrap again.
If no dialog appears, open Terminal and run:

  xcode-select --install
EOF
  exit 2
}

install_homebrew() {
  if command -v brew >/dev/null 2>&1; then
    return
  fi

  if [[ -x /opt/homebrew/bin/brew ]]; then
    eval "$(/opt/homebrew/bin/brew shellenv)"
    return
  fi

  if [[ -x /usr/local/bin/brew ]]; then
    eval "$(/usr/local/bin/brew shellenv)"
    return
  fi

  log "🍺 Installing Homebrew..."
  local installer
  installer="$(mktemp)"
  curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh -o "$installer"
  /bin/bash "$installer"
  rm -f "$installer"

  if [[ -x /opt/homebrew/bin/brew ]]; then
    eval "$(/opt/homebrew/bin/brew shellenv)"
  elif [[ -x /usr/local/bin/brew ]]; then
    eval "$(/usr/local/bin/brew shellenv)"
  else
    die "Homebrew finished without creating a brew executable."
  fi
}

append_line_once() {
  local line="$1"
  local file="$2"
  touch "$file"
  grep -Fqx "$line" "$file" || printf '\n%s\n' "$line" >> "$file"
}

configure_homebrew_path() {
  local brew_bin
  brew_bin="$(command -v brew)"
  append_line_once "eval \"\$($brew_bin shellenv)\"" "$HOME/.zprofile"
}

install_brew_bundle() {
  log "📦 Installing Homebrew packages and apps..."
  brew bundle --file="$SCRIPT_DIR/Brewfile"
}

install_oh_my_zsh() {
  if [[ -d "$HOME/.oh-my-zsh" ]]; then
    return
  fi

  log "⚡ Installing Oh My Zsh..."
  local installer
  installer="$(mktemp)"
  curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh -o "$installer"
  sh "$installer" "" --unattended
  rm -f "$installer"
}

install_or_update_repo() {
  local url="$1"
  local destination="$2"
  local label="$3"

  if [[ -d "$destination/.git" ]]; then
    log "↻ Updating $label..."
    git -C "$destination" pull --ff-only
    return
  fi

  if [[ -e "$destination" ]]; then
    log "↷ Keeping existing non-Git $label at $destination"
    return
  fi

  log "↓ Installing $label..."
  git clone --depth=1 "$url" "$destination"
}

ensure_backup_dir() {
  if [[ -z "$BACKUP_DIR" ]]; then
    BACKUP_DIR="$BACKUP_ROOT/$(date '+%Y%m%d-%H%M%S')"
    mkdir -p "$BACKUP_DIR"
  fi
}

install_config() {
  local source="$1"
  local destination="$2"

  if [[ -f "$destination" ]] && ! cmp -s "$source" "$destination"; then
    ensure_backup_dir
    cp -p "$destination" "$BACKUP_DIR/$(basename "$destination")"
    printf 'Backed up %s to %s\n' "$destination" "$BACKUP_DIR"
  fi

  install -m 0644 "$source" "$destination"
}

main() {
  log "🚀 Eddie Dev Bootstrap"
  ensure_macos
  ensure_command_line_tools
  install_homebrew
  configure_homebrew_path
  install_brew_bundle
  install_oh_my_zsh

  local custom_dir="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}"
  install_or_update_repo \
    https://github.com/romkatv/powerlevel10k.git \
    "$custom_dir/themes/powerlevel10k" \
    Powerlevel10k
  install_or_update_repo \
    https://github.com/zsh-users/zsh-autosuggestions.git \
    "$custom_dir/plugins/zsh-autosuggestions" \
    zsh-autosuggestions
  install_or_update_repo \
    https://github.com/zsh-users/zsh-syntax-highlighting.git \
    "$custom_dir/plugins/zsh-syntax-highlighting" \
    zsh-syntax-highlighting

  log "📄 Installing shell configuration..."
  install_config "$SCRIPT_DIR/.zshrc" "$HOME/.zshrc"
  install_config "$SCRIPT_DIR/.p10k.zsh" "$HOME/.p10k.zsh"

  log "✅ Bootstrap complete"
  cat <<'EOF'

Open a new iTerm2 window, then select:
  Settings → Profiles → Text → Font → Hack Nerd Font Mono

Recommended font size: 13 or 14.
EOF
}

if [[ "${BASH_SOURCE[0]}" == "$0" ]]; then
  main "$@"
fi
