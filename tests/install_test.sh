#!/usr/bin/env bash

set -Eeuo pipefail

REPO_ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
TEST_HOME="$(mktemp -d)"

cleanup() {
  [[ "$TEST_HOME" == /tmp/* || "$TEST_HOME" == /var/* || "$TEST_HOME" == /private/var/* ]] || return
  rm -rf -- "$TEST_HOME"
}
trap cleanup EXIT

export HOME="$TEST_HOME"
source "$REPO_ROOT/install.sh"

append_line_once "test-path-line" "$HOME/.zprofile"
append_line_once "test-path-line" "$HOME/.zprofile"
[[ "$(grep -Fxc test-path-line "$HOME/.zprofile")" -eq 1 ]]

printf 'old config\n' > "$HOME/.zshrc"
install_config "$REPO_ROOT/.zshrc" "$HOME/.zshrc"
[[ -f "$BACKUP_DIR/.zshrc" ]]
grep -Fqx 'old config' "$BACKUP_DIR/.zshrc"
cmp -s "$REPO_ROOT/.zshrc" "$HOME/.zshrc"

mkdir -p "$HOME/existing-plugin"
install_or_update_repo \
  https://invalid.example/repo.git \
  "$HOME/existing-plugin" \
  existing-plugin

printf 'install helper tests: ok\n'
