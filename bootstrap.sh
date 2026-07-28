#!/usr/bin/env bash

set -Eeuo pipefail

ARCHIVE_URL="https://github.com/Eddie425/eddie-dev-bootstrap/archive/refs/heads/main.tar.gz"
WORK_DIR="$(mktemp -d)"

cleanup() {
  rm -rf "$WORK_DIR"
}
trap cleanup EXIT

printf 'Downloading Eddie Dev Bootstrap...\n'
curl -fsSL "$ARCHIVE_URL" -o "$WORK_DIR/bootstrap.tar.gz"
mkdir -p "$WORK_DIR/repo"
tar -xzf "$WORK_DIR/bootstrap.tar.gz" --strip-components=1 -C "$WORK_DIR/repo"

/bin/bash "$WORK_DIR/repo/install.sh"
