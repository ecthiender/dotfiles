# Dotfiles

This is a collection of tools, configuration files, shell aliases, and scripts
to setup my dev environment.

Mainly it has:

* neovim
* tmux
* zsh
* Alacritty
* git, SSH
* rsync
* Emacs (for org-mode backend)
* and many more things

# Usage

If you want to use this, then I recommend to go through the various
setup/config files to modify them according to your needs.

**IMPORTANT**: Remember to edit the `gitconfig` file, to have your credentials!

Once done modifying, to install the environment, run the `install` script:

```shell
$ ./install
```

The installer detects the OS:

- **Arch Linux / Arch-based**: installs packages with `pacman`.
- **macOS**: installs packages with Homebrew (`brew`), including the
  `font-iosevka-nerd-font` cask, and sets up a LaunchAgent for the Alacritty
  theme switcher instead of a systemd user unit.

It also creates a stable `~/.dotfiles` symlink pointing at this repo, so the
shell/tmux configs work regardless of where you cloned it (e.g.
`~/codeyard/dotfiles`).

## macOS prerequisites

```shell
# Xcode command line tools (needed by treesitter/telescope builds, git, etc.)
$ xcode-select --install

# Homebrew
$ /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
```

Then from this repo:

```shell
$ ./install
```

Notes:

- `zsh` is already the default login shell on macOS; the installer will not
  change it unless `$SHELL` is not zsh.
- Doom Emacs installs to `~/.emacs.d`, initializes the `sources/doom+` modules
  submodule, and runs `doom sync` (this takes a while).
- Homebrew's `alacritty` cask was disabled for failing the macOS Gatekeeper
  check, so `install` fetches the official Alacritty `.dmg` from GitHub
  releases, copies `Alacritty.app` to `/Applications`, clears the quarantine
  flag, and links the `alacritty` CLI into Homebrew's `bin`.
- The Alacritty theme switcher runs as a LaunchAgent and polls
  `AppleInterfaceStyle` every 5 seconds to follow light/dark mode. On
  Linux/GNOME it monitors `org.gnome.desktop.interface color-scheme` instead.
- Neovim follows the same OS appearance setting and switches the Tairiki
  theme between its dark (`tomorrow`) and light (`light`) palettes. It checks
  at startup, on terminal focus, and every 5 seconds while running; on macOS
  it reads `AppleInterfaceStyle`, and on GNOME it reads
  `org.gnome.desktop.interface color-scheme`.
- The `xplane/` and `tmux/segments/` scripts are Linux-specific/unused and are
  not part of the macOS setup.
