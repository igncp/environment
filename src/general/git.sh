#!/usr/bin/env bash

set -euo pipefail

provision_setup_general_git() {
  cat >~/.gitconfig <<"EOF"
[user]
  email = foo@bar.com
  name = Foo Bar
[core]
  editor = vim
  # 改進終端中 unicode 字元的顯示 (例如文件中的漢字)
  quotepath = off
[alias]
  l = log --pretty=format:'%Cred%h%Creset%C(yellow)%d%Creset %s %C(bold blue)%an %Cgreen[%ad]%Creset' --date=short
  reb = rebase -i --committer-date-is-author-date
[pull]
  rebase = false
EOF

  if [ "$THEME" == "dark" ]; then
    cat >>~/.gitconfig <<"EOF"
[color "diff-highlight"]
  oldNormal = "#d67a6f"
  oldHighlight = "#d67a6f reverse"
  newNormal = "#bdffcd"
  newHighlight = "#bdffcd reverse"
[color "diff"]
  meta = "#ffff77"
  frag = "#333333 #dddddd"
  func = "#666666 #dddddd"
  old = "#d67a6f"
  new = "#bdffcd"
  whitespace = "#0000ff reverse"
EOF
  else
    cat >>~/.gitconfig <<"EOF"
[color "diff-highlight"]
  oldNormal = "#bb0000"
  oldHighlight = "#bb0000 reverse"
  newNormal = "#009900"
  newHighlight = "#009900 reverse"
[color "diff"]
  meta = "#0000cc"
  frag = "#333333 #dddddd"
  func = "#666666 #dddddd"
  old = "#bb0000"
  new = "#009900"
  whitespace = "#0000ff reverse"
EOF
  fi

  git config --global pull.rebase false
  git config --global push.autoSetupRemote true
}
