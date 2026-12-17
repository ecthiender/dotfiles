#!/bin/bash
# Script to start my tmux sessions

# Make sure locale is UTF-8
if [[ -n "${LANG:-}" ]]; then
  locale=$(echo "$LANG" | cut -d '.' -f 1)
  export LC_ALL="$locale.UTF-8"
fi
export DISABLE_AUTO_TITLE="true"

tmuxp load -2 -y work pers
