# Agent / handoff context

## Project

Personal dotfiles repo (originally Arch Linux) ported to macOS (Apple Silicon,
macOS 26.x, Homebrew at `/opt/homebrew`, Xcode CLT). Work is on branch
`macos-support`; `master` is untouched.

## What the setup does on macOS

- `./install` is idempotent and detects `Darwin` vs `Linux`. Re-run it from the
  repo root after any failure; it resumes/skips completed steps.
- Homebrew formulae: `bash bat bc btop coreutils emacs fd fzf gawk gh git glab
  gnu-sed htop jq neovim nowplaying-cli ripgrep tmux tmuxp tree tree-sitter-cli`.
- Homebrew casks: `font-iosevka-nerd-font`, `font-noto-sans-symbols-2`.
  `zsh`/`openssh` rely on macOS built-ins.
- Alacritty: Homebrew's `alacritty` cask was disabled upstream (Gatekeeper,
  2026-09-01). `install_alacritty_macos()` downloads the latest official GitHub
  release DMG (v0.17.0), copies `Alacritty.app` to `/Applications`, clears the
  quarantine xattr, and symlinks the CLI into `/opt/homebrew/bin/alacritty`.
- Theme switcher: `alacritty/alacritty-theme-switcher.sh` uses macOS
  `AppleInterfaceStyle` and `--once` to seed
  `~/.config/alacritty/themes/current_theme.toml`. Installed as LaunchAgent
  `com.ecthiender.alacritty-theme-switcher` generated from
  `launchd/alacritty-theme-switcher.plist` (substitutes `__HOME__`).
- Symlinks: `~/.dotfiles -> <repo>` plus configs under `$HOME` (alacritty, nvim,
  doom.d, zshrc/zshenv, tmux.conf, tmuxp, gitconfig, aliases, withenv, stack).
  `create_symlinks` uses `ln -sfn`.
- Doom Emacs: cloned to `~/.emacs.d`, then
  `git -C ~/.emacs.d submodule update --init --recursive` (populates
  `sources/doom+` modules), then `~/.emacs.d/bin/doom sync` (slow, several
  minutes). `doom.d/packages.el` must use `(package! ...)`; `use-package!` lives
  in `doom.d/config.el`.
- Neovim: `neovim/init.lua` maps `lua_ls` -> `lua-language-server` for Mason
  tool installer, and uses `require("nvim-treesitter").install({...})` (main
  branch no longer supports `ensure_installed`/highlight opts). Lazy lockfile
  was refreshed.
- tmux: TPM plugins installed (`tmux-sensible`, `tmux-yank`,
  `tokyo-night-tmux`). Tokyo Night needs bash >= 4 (associative arrays) plus
  `bc`, `coreutils`, `gawk`, `gsed`, `jq`, `nowplaying-cli`; Homebrew `bash`
  supplies `/opt/homebrew/bin/bash` and `#!/usr/bin/env bash` picks it up.
  Existing tmux servers need `tmux source-file ~/.tmux.conf` to reload theme.
- zsh/zinit: `zsh/zshenv` exports Homebrew dirs for non-login shells. The
  oh-my-zsh `macos` plugin is not loaded via zinit (`OMZP::macos` only fetches
  one file and its `source "${0:h:A}/music|spotify|lpm"` lines fail); instead a
  trimmed copy lives at `zsh/macos_plugin.zsh` (without music/spotify/lpm) and
  is sourced from `zsh/zinit_zshrc.zsh`. `compinit` runs before plugin loading
  so plugin `compdef` calls work. Linux branch still loads
  `archlinux`/`command-not-found`.
- Other portable fixes: `scripts/withenv` uses portable UTC date;
  `shell/aliases` + `shell/functions.sh` handle macOS `pbcopy`/`ls -G`/notify
  and no-op Linux-only helpers; tmuxp paths use `~/work` / `~/codeyard`;
  `neovim/lua/custom/plugins/dev.lua` guards missing `~/codeyard/daak.nvim`;
  `tmux/tmux.conf` logs to `~/.dotfiles/tmux_install.log`; `*.log` is
  gitignored; README documents macOS behavior.
- Deliberately untouched: `~/.ssh` keys and existing `~/.zprofile`.

## Verified state

- `./install` exits 0 and is idempotent; all symlink targets valid.
- `alacritty --version` reports 0.17.0; LaunchAgent loaded in `launchctl list`;
  `current_theme.toml` exists.
- `~/.emacs.d/bin/doom sync` succeeded (~145 packages; `lsp-pyright`,
  `lsp-haskell`, `haskell-mode` built).
- Neovim installed `lua-language-server` + `stylua` via Mason and compiled
  treesitter parsers (24).
- tmux TPM plugins installed; `tmuxp load -d work` and `pers` work.
- Tokyo Night tmux status style applies (`bg=#1A1B26`) in fresh/reloaded
  servers; fresh interactive zsh and fresh tmux session start with no errors.
- `zsh -i -c exit` in a non-tty prints harmless `can't change option: zle`
  from prompt/plugin setup; not an issue in real interactive terminals.

## Useful commands

```sh
./install > /tmp/dotfiles-install.log 2>&1   # idempotent resume
zsh -i -c 'exit'                             # check zsh startup errors
tmux -L test -f ~/.tmux.conf new-session -d -s t && tmux -L test kill-server
tmux source-file ~/.tmux.conf                # reload running tmux server
~/.emacs.d/bin/doom sync                     # after Doom config changes
nvim --headless "+Lazy! sync" +qa            # after Neovim plugin changes
```
