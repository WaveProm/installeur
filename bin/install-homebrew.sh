#!/bin/bash
set -u -o pipefail

PACKAGE=$1

install_command_line_tools() {
  local placeholder=/tmp/.com.apple.dt.CommandLineTools.installondemand.in-progress label
  touch "$placeholder"
  label=$(softwareupdate -l 2>/dev/null | sed -n 's/^.*Label: \(Command Line Tools.*\)$/\1/p' | sort -V | tail -n 1)
  if [[ -n $label ]] && softwareupdate -i "$label"; then
    xcode-select --switch /Library/Developer/CommandLineTools
  fi
  rm -f "$placeholder"
}

/usr/sbin/installer -pkg "$PACKAGE" -target / || exit 1
xcode-select --print-path >/dev/null 2>&1 && exit 0
install_command_line_tools </dev/null >/dev/null 2>&1 &
disown
