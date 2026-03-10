#!/usr/bin/env bash

set -euo pipefail

if [[ "$(uname -s)" != "Darwin" ]]; then
  printf 'skip  macOS defaults are only available on macOS\n'
  exit 0
fi

defaults write -g InitialKeyRepeat -int 10
defaults write -g KeyRepeat -int 1

printf 'done  applied macOS keyboard settings\n'
printf '      InitialKeyRepeat=10\n'
printf '      KeyRepeat=1\n'
printf 'note  some macOS settings may require logging out and back in\n'
