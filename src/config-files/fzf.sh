export FZF_COMPLETION_TRIGGER='['
export FZF_DEFAULT_OPTS='--bind=pgup:preview-page-up,pgdn:preview-page-down,ctrl-j:preview-down,ctrl-k:preview-up --preview-window right:wrap --color=dark'
AG_DIRS() { ag -u --hidden --ignore .git -g "" "$@" | xargs dirname | sort | uniq; }
export FZF_ALT_C_COMMAND="AG_DIRS"

__FZFBookmarkedCommands() {
  if [ -r /etc/provision/bookmarked-commands ]; then
    bookmarks=/etc/provision/bookmarked-commands
  else
    bookmarks="$HOME/.bookmarked-commands"
  fi
  fzf --height 100% --border -m --ansi --no-sort --reverse --multi --bind 'ctrl-s:toggle-sort' --header '按 Ctrl-S 切換排序' <"$bookmarks"
}

__FZFScriptsRaw() {
  if [ -d /etc/provision/environment-scripts ]; then
    scripts_dir=/etc/provision/environment-scripts/
  else
    scripts_dir="$HOME/development/environment/src/scripts/toolbox"
  fi
  files=$(find "$scripts_dir" -mindepth 1 -type f ! -name '*.md' ! -path '*/node_modules/*' -name '*.sh' ! -path '*/misc/*')
  files="$files\n$(find "$HOME/.scripts/toolbox" -type f 2>/dev/null || true)"
  printf '%b\n' "$files" | fzf --height 100% --border -m -q "'" --ansi --no-sort --reverse --multi --bind 'ctrl-s:toggle-sort' --header '按 Ctrl-S 切換排序'
}

__FZFScripts() {
  local script
  while IFS= read -r script; do
    bash "$script"
  done < <(__FZFScriptsRaw)
}
