#!/usr/bin/env bash

# Switch Alacritty themes based on the OS dark/light mode setting.
# - macOS: AppleInterfaceStyle (polled, since launchd has no file watcher)
# - Linux/GNOME: org.gnome.desktop.interface color-scheme (monitored via gsettings)

set -uo pipefail

# My alacritty theme paths for dark/light modes
DARK_THEME="$HOME/.config/alacritty/themes/themes/tomorrow_night.toml"
LIGHT_THEME="$HOME/.config/alacritty/themes/themes/ashes_light.toml"
CURRENT_THEME="$HOME/.config/alacritty/themes/current_theme.toml"

last_mode=""

mkdir -p "$(dirname "$CURRENT_THEME")"

current_mode() {
  if [[ "$(uname -s)" == "Darwin" ]]; then
    if [[ "$(defaults read -g AppleInterfaceStyle 2>/dev/null || echo Light)" == "Dark" ]]; then
      echo "dark"
    else
      echo "light"
    fi
  else
    if [[ "$(gsettings get org.gnome.desktop.interface color-scheme 2>/dev/null || true)" == *"prefer-dark"* ]]; then
      echo "dark"
    else
      echo "light"
    fi
  fi
}

update_theme() {
  local mode
  mode="$(current_mode)"

  # Avoid touching the config (and forcing an Alacritty reload) on every poll.
  [[ "$mode" == "$last_mode" ]] && return 0
  last_mode="$mode"

  if [[ "$mode" == "dark" ]]; then
    echo "Switching to Dark Theme"
    ln -sfn "$DARK_THEME" "$CURRENT_THEME"
  else
    echo "Switching to Light Theme"
    ln -sfn "$LIGHT_THEME" "$CURRENT_THEME"
  fi

  # Touch the theme file to ensure Alacritty reloads
  touch "$CURRENT_THEME" 2>/dev/null || true
}

# Run once on startup to sync state
update_theme

# `--once` just applies the current mode and exits (used by the installer).
if [[ "${1:-}" == "--once" ]]; then
  exit 0
fi

if [[ "$(uname -s)" == "Darwin" ]]; then
  # No event stream available; poll for appearance changes.
  while sleep 5; do
    update_theme
  done
else
  # Monitor for changes
  gsettings monitor org.gnome.desktop.interface color-scheme 2>/dev/null | while read -r _; do
    update_theme
  done
fi
