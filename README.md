# Eddie Dev Bootstrap

Bootstrap a new Mac with Eddie's shell, terminal, and command-line setup.

## Quick start

Open Terminal and run:

```bash
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Eddie425/eddie-dev-bootstrap/main/bootstrap.sh)"
```

On a new Mac, Apple Command Line Tools must finish installing before Homebrew
can run. If macOS opens an installation dialog, finish it and run the same
command again.

Homebrew may request the Mac administrator password while creating
`/opt/homebrew`. Password input is intentionally invisible in Terminal.

## What it installs

- Homebrew
- Git, GitHub CLI, fzf, wget, and zoxide
- iTerm2 and Hack Nerd Font
- Oh My Zsh with Powerlevel10k
- zsh autosuggestions and syntax highlighting
- This repository's `.zshrc` and `.p10k.zsh`

## Safe to run again

The installer is idempotent:

- Homebrew packages and apps are skipped when already installed.
- Oh My Zsh, Powerlevel10k, and plugins are installed once and updated later.
- Existing non-Git theme or plugin directories are kept unchanged.
- Changed `.zshrc` and `.p10k.zsh` files are backed up under
  `~/.eddie-dev-bootstrap-backups/<timestamp>/` before replacement.
- Homebrew PATH setup is added to `~/.zprofile` only once.

## After installation

Open a new iTerm2 window and select:

**Settings → Profiles → Text → Font → Hack Nerd Font Mono**

Font size 13 or 14 works well. To redesign the prompt later, run:

```bash
p10k configure
```

## Install from a clone

```bash
git clone https://github.com/Eddie425/eddie-dev-bootstrap.git
cd eddie-dev-bootstrap
./install.sh
```

## Validate changes

```bash
bash -n install.sh bootstrap.sh tests/install_test.sh
zsh -n .zshrc .p10k.zsh
bash tests/install_test.sh
```
