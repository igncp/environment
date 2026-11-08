#!/usr/bin/env bash

set -euo pipefail

provision_setup_general_fzf() {
  cat >>~/.shellrc <<"EOF"
source "$HOME/development/environment/src/config-files/fzf.sh"
EOF

  if [ ! -e ~/.bookmarked-commands ]; then
    cp ~/development/environment/src/config-files/bookmarked-commands ~/.bookmarked-commands
  fi

  cat >>~/.bashrc <<"EOF"
bind '"\er": redraw-current-line'
bind '"\C-q\C-q": "$(__FZFBookmarkedCommands)\e\C-e\er"'
bind '"\C-q\C-w": "$(__FZFBookmarkedCommands)\e\C-e\er\n"'
bind '"\C-q\C-a": "$(__FZFScripts)\e\C-e\er"'
bind '"\C-q\C-s": "$(__FZFScripts)\e\C-e\er\n"'
EOF
}
