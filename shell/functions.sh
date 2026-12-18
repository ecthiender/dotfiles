#!/usr/bin/zsh
# This file contains various shell helper functions for productivity and convenience

# https://unix.stackexchange.com/a/115431
THIS_SCRIPT_DIR=${0:a:h}

# Fix the nameservers in /etc/resolv.conf to be sane ones, and not some ISP's
fixnameservers() {
  if [[ "$OSTYPE" == darwin* ]]; then
    echo "macOS manages DNS via System Settings; not touching /etc/resolv.conf."
    return 0
  fi
  sudo su -c 'echo "nameserver 1.1.1.1" > /etc/resolv.conf'
  sudo su -c 'echo "nameserver 8.8.8.8" >> /etc/resolv.conf'
}

# Fix when the psmouse driver fucks up fucking up the touchpad
fixmouse() {
  if [[ "$OSTYPE" == darwin* ]]; then
    echo "Not applicable on macOS."
    return 0
  fi
  sudo modprobe -r psmouse
  sudo modprobe psmouse
}

# find out detailed disk usage of a directory
dusage() {
  if [[ -z "$1" ]]; then
    echo "Prints detailed disk usage of a directory."
    echo "Usage: dusage <directory-name>"
  else
    du -ah -d 1 $1 | sort -hr
  fi
}

# commenting this out, because pure zsh theme doesnt work
# see: https://github.com/sindresorhus/pure/issues/487#issuecomment-520242592
# overload/overwrite cat to run ls if the argument is a directory
#cat() {
#  test -f "$1" && command cat "$1" || ls "$1"
#}

# augment the docker stats commmand to have a default formatting
docker() {
  if [[ $@ == "stats" ]]; then
    command docker stats --format \
      "table {{.Name}}\t{{.CPUPerc}}\t{{.MemUsage}}\t{{.MemPerc}}\t{{.NetIO}}\t{{.BlockIO}}\t{{.PIDs}}"
  else
    command docker $@
  fi
}

# alert via desktop notification if a long running command (e.g builds) fails
# (helpful when you are away from the terminal)
shout() {
  echo ${pipestatus[@]}
  if [[ $last_status -ne 0 ]]; then
    #data=$(cat /dev/stdin)
    echo "Failed: command: "
  fi
}

# Cross-platform desktop notification helper
notify() {
  local title="${1:-Terminal}"
  local message="${2:-Done}"
  if [[ "$OSTYPE" == darwin* ]]; then
    osascript -e "display notification \"${message//\"/\\\"}\" with title \"${title//\"/\\\"}\"" >/dev/null 2>&1 || true
  elif command -v notify-send >/dev/null 2>&1; then
    notify-send "$title" "$message" >/dev/null 2>&1 || true
  fi
}

# Use like: `sleep 10; alert` to get a notification about the previous command
alert() {
  local status=$?
  if [[ $status -eq 0 ]]; then
    notify "Command finished" "Success"
  else
    notify "Command failed" "Exit status: $status"
  fi
}

# Fix when zsh_history becomes corrupt
# http://superuser.com/questions/957913/how-to-fix-and-recover-a-corrupt-history-file-in-zsh
fix_zsh_history() {
  mv ~/.zsh_history ~/.zsh_history_bad
  strings ~/.zsh_history_bad > ~/.zsh_history
  fc -R ~/.zsh_history
}

urldecode() {
  if [[ -z "$1" ]]; then
    echo "ERROR: URL required"
    exit 1;
  fi
  echo "$1" | awk -niord '{printf RT?$0chr("0x"substr(RT,2)):$0}' RS=%..
}

# Update dev env setup
updateenv() {
  echo ">> Updating zsh system.."
  zinit update
  if prompt_confirm "Update Doom Emacs??"; then
    updatedoom
  fi
}

updatedoom() {
  echo ">> Upgrading doom emacs.."
  ~/.emacs.d/bin/doom upgrade
}

# stack new to command to use my stack template
stacknew() {
  (
  if [[ -z "$1" ]]; then
    echo "ERROR: project name required. Usage: stacknew <project-name>"
    exit 1;
  fi
  stack new --bare "$1" ~/.stack/templates/anonray.hsfiles
  )
}

timezsh() {
  shell=${1-$SHELL}
  for i in $(seq 1 10); do
    time $shell -i -c exit
  done
}

prompt_confirm() {
  while true; do
    echo "\n"
    read -r "REPLY?${1:-Continue?} [y/N]: "
    case ${(L)REPLY} in
      y|yes) echo ; return 0 ;;
      n|no) echo ; return 1 ;;
      *) echo "invalid response" ;;
    esac
  done
}

# Source another script which has non-public helper functions
if [ -f "$THIS_SCRIPT_DIR/private/functions.sh" ]; then
  source "$THIS_SCRIPT_DIR/private/functions.sh"
fi
