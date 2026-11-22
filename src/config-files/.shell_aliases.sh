PROVISION_CONFIG="$HOME/development/environment/project/.config"

alias ag="rg -S --hidden --follow --colors='path:fg:0xaa,0xaa,0xff'"
alias agg='ag --hidden --ignore node_modules --ignore .git'
alias b='bash'
alias cp="cp -r"
alias dp="docker ps -a"
alias f='fd --type f .'
alias h="sad"
alias htop="htop --no-color"
alias khal='LC_ALL= LC_TIME=en_US.UTF-8 khal'
alias l="less"
alias L="less -N -S"
alias ll="ls -lahv --color=always"
alias lsblk="lsblk -f"
alias m="mkdir -p"
alias rm="rm -rf"
alias rsr="rsync --remove-source-files -av --progress"
alias s='sd'
alias scp="scp -r"
alias tree="tree -a"
alias up='up -o /tmp/up-result.sh'
alias wget="wget -c"

j() { cat $1 | jq -S "${@:2}" | less; }

alias W='watch --color -n 1 '
alias W2='watch --color -n 2 '
alias W5='watch --color -n 5 '

alias BashClean='env -i bash --norc --noprofile'

# 對於區分大小寫，使用 `-f I`
S() { fd --type f . ${3:-.} | h "$1" "$2" "${@:4}"; }
SK() { fd --type f . ${3:-.} | h "$1" "$2" -k "${@:4}"; }

dl() {
  CONTAINER="$(docker ps -a | grep $1 | awk '{ print $1; }' || true)"
  echo "$CONTAINER"
  if [ "$(echo $CONTAINER | wc -l)" = "1" ]; then
    docker logs $CONTAINER "${@:2}"
  else
    docker logs "$@"
  fi
}

dlf() {
  CONTAINER="$(docker ps -a | grep $1 | awk '{ print $1; }' || true)"
  if [ -n "$CONTAINER" ]; then
    docker logs -f $CONTAINER "${@:2}"
  fi
}

de() {
  CONTAINER="$(docker ps | grep $1 | awk '{print $1}' || true)"
  if [ -n "$CONTAINER" ]; then docker exec -it $CONTAINER /bin/bash; fi
}

drb() {
  docker run -it --rm "${@:2}" $1 /bin/bash
}

alias ca="~/.local/bin/canto-cli"

alias PsGrep='ps aux | grep -v grep | grep -i'
alias KillPort='GetProcessUsingPortAndKill'

alias PingFast='ping -c 5'
alias DNSLookup='nslookup'
alias TraceRoute='traceroute -m 15'

alias DiskFree='df -h | grep -v tmpfs | grep -v loop'
alias MemInfo='free -h'

alias EditHosts='sudo $EDITOR /etc/hosts'
alias EditAliases='$EDITOR ~/development/environment/src/config-files/.shell_aliases.sh'
alias GitAutoPush="$HOME/development/environment/src/scripts/git_auto_push.sh"

export GIT_PAGER=less

GitAdd() {
  git add -A "$@"
  git status -u
}
GitCloneRepo() {
  SOURCE=$1
  TARGET=$2
  rm -rf "$TARGET"
  mkdir -p "$TARGET"
  cp -r "$SOURCE"/.git "$TARGET"
  cd "$TARGET" && git reset --hard
  echo "已移至目標目錄：$TARGET"
}
GitFilesAddedDiff() {
  GitAddAll 2>&1 >/dev/null
  R_PATH="$(git rev-parse --show-toplevel)"
  git diff --name-only --diff-filter=A "$@" | sed "s|^|$R_PATH/|"
}
GitDiff() { git diff --color "$@"; }
GitsShow() { git show --color "$@"; }
GitOpenStatusFiles() { "$EDITOR" -p $(git status --porcelain "$1" | grep -vE "^ D" | sed s/^...//); }
GitPrintRemoteUrl() { git config --get "remote.${1:-origin}.url"; }
GitRemoteReset() {
  REMOTE_URL="$1"
  REMOTE_NAME="${2:-origin}"
  git remote rm "$REMOTE_NAME"
  git remote add "$REMOTE_NAME" "$REMOTE_URL"
  git remote -v
}
GitRemoteConvertToPrivate() {
  CURRENT_REMOTE=$(git config --get "remote.origin.url")
  NEW_REMOTE=$(echo "$CURRENT_REMOTE" | sed 's|_private.git$|.git|' | sed 's|\.git$|_private.git|')
  git remote rm origin
  git remote add origin "$NEW_REMOTE"
  git remote -v
}
GitRemoteConvertToPublic() {
  CURRENT_REMOTE=$(git config --get "remote.origin.url")
  NEW_REMOTE=$(echo "$CURRENT_REMOTE" | sed 's|_private.git$|.git|')
  git remote rm origin
  git remote add origin "$NEW_REMOTE"
  git remote -v
}
GitResetLastCommit() {
  LAST_COMMIT_MESSAGE=$(git log -1 --pretty=%B)
  git reset --soft HEAD^
  git add -A .
  git commit -m "$LAST_COMMIT_MESSAGE" "$@"
}
GitRevertCode() {
  git reset "$1"
  rm -rf "$1"
  git checkout -- "$1"
  git status
}
GitFilesByAuthor() {
  DEFAULT_AUTHOR="$(git config user.name)"
  AUTHOR="${1:-$DEFAULT_AUTHOR}"
  git log --pretty="%H" --author="$AUTHOR" | while read -r commit_hash; do
    git show --oneline --name-only "$commit_hash" | tail -n+2
  done | sort | uniq | grep .
}
GitFilesByAuthorLatest() {
  git ls-files -z "$@" | xargs --null -I % sh -c 'printf "%s " "%"; git annotate -p "$1" | sed -nr '\''/^author /{s/^author (.*)/\1/;p}'\'' | sort | uniq | awk '\''{printf "%s ", $0} END {print ""}'\''' sh %
}
GitFilesByAuthorLatestGrep() { GitFilesByAuthorLatest "${@:2}" | grep -i "$1" | grep -o '^[^ ]* '; }
GitLastFiles() { GIT_PAGER='' git show --name-only "${1:-HEAD}" | tail -n +2; }
GitDeleteMergedBranches() {
  MAIN_BRANCH="${1:-main}"
  echo "刪除已合併到 $MAIN_BRANCH 嘅分支..."
  git branch --merged "$MAIN_BRANCH" | grep -v "\* $MAIN_BRANCH" | grep -v "^\* " | grep -v "  $MAIN_BRANCH$" | xargs -r git branch -d
}
GitFindCommit() {
  if [ -z "$1" ]; then echo "用法：GitFindCommit <搜尋詞>" && return; fi
  GIT_PAGER='' git log --all --oneline --grep="$1" -i
}
GitBlame() {
  FILE="$1"
  if [ -z "$FILE" ]; then echo "用法：GitBlame <檔案>" && return; fi
  git blame --date=short -w "$FILE" "${@:2}"
}

alias ga='GitAdd'
alias gc="git checkout -B"
alias gca="git commit --amend"
alias gl="git l"
alias gp="git push"
alias gr="git remote -v"
alias grh="git reset --hard"
alias gs="git show"
alias gss='git commit -v -t $(git rev-parse --show-toplevel)/.git/COMMIT_EDITMSG'
alias g-='git checkout -'

unalias g gd gn gx 2>/dev/null || true

gx() {
  BRANCH=${1:-main}
  git merge "$BRANCH"
  git reset "$(git merge-base HEAD "$BRANCH")"
}

gd() { git diff "${1:-HEAD}" "${@:2}"; }
g() { eval "git commit -m '$@'"; }
gn() { eval "git commit --no-verify -m '$@'"; }

GitBranchOrder() {
  git branch "$@" -a --sort=creatordate --format "%(creatordate:relative);%(committername);%(refname)" |
    sed "s|refs/remotes/origin/||" |
    grep -v ";HEAD$" |
    column -s ";" -t |
    tac | less
}

__gw_get_repo_name() {
  local repo_name="$(basename "$(git rev-parse --show-toplevel)")"
  repo_name="${repo_name%%__*}"
  echo "$repo_name"
}
alias gw='git worktree'
alias gwl='git worktree list'
gwn() {
  local branch_name="$1"
  if [ -z "$branch_name" ]; then
    echo "用法：gwn <分支名稱>"
    return 1
  fi
  local repo_name="$(__gw_get_repo_name)"
  local worktree_path="$(mktemp -d "$(git rev-parse --show-toplevel)"/../${repo_name}__XXXXXX)"
  git worktree add "$worktree_path" -b "$branch_name"
  cd "$worktree_path"
}
gwc() {
  local cd_path="$(git worktree list | fzf | awk '{print $1}')"
  if [ -n "$cd_path" ]; then cd "$cd_path"; fi
}
gwr() {
  local worktree_path="$(git worktree list | fzf | awk '{print $1}')"
  if [ -n "$worktree_path" ]; then
    local repo_name="$(__gw_get_repo_name)"
    cd "$(git rev-parse --show-toplevel)"/../${repo_name}
    git worktree remove "$worktree_path"
    echo "已移除工作樹：$worktree_path"
  fi
}
gwo() {
  local branch_name="$1"
  if [ -z "$branch_name" ]; then
    echo "用法：gwo <現有分支名稱>"
    return 1
  fi
  local repo_name="$(__gw_get_repo_name)"
  local worktree_path="$(mktemp -d "$(git rev-parse --show-toplevel)"/../${repo_name}__XXXXXX)"
  git worktree add "$worktree_path" "$branch_name"
  cd "$worktree_path"
}

alias GitAddAll='GitAdd "$(git rev-parse --show-toplevel)"'
alias GitBranchesCompare='git log --left-right --graph --cherry-pick --oneline'
alias GitCleanAll='git clean -fxd'
alias GitConfig='"$EDITOR" .git/config'
alias GitEditorCommit='git commit -v'
alias GitListConflictFiles='git diff --name-only --relative --diff-filter=U'
alias GitListFilesChangedHistory='git log --pretty=format: --name-only | sort | uniq -c | sort -rg'
alias GitRebaseResetAuthorContinue='git commit --amend --reset-author --no-edit; git rebase --continue'
alias GitRebaseCopyPreviousAuthorDate='git commit --amend --no-edit --date="$(git show -s --format=%aD HEAD^)"'
alias GitRemotes='git remote -v'
alias GitStashApply='git stash apply'
alias GitStashList='git stash list'
alias GitStashName='git stash push -m'
alias GitSubmodulesUpdate='git submodule update --init --recursive'

GitConfigureRepoSSH() {
  if [ -z "$1" ]; then echo "缺少 SSH 密鑰路徑" && return; fi
  if [ ! -f "$1" ]; then echo "檔案路徑唔存在" && return; fi
  git config core.sshCommand "ssh -i $1 -F /dev/null"
}

alias GitLogGraph='git log --graph --oneline --all --decorate'
alias GitLogMe='git log --author="$(git config user.name)"'
alias GitLogToday='git log --since="midnight" --oneline'

alias tl='tmux list-sessions'
alias ts='tmux new-session -s'
alias td='tmux detach'

alias Lsblk="lsblk -f | less -S"

for i in $(seq 1 20); do
  eval "alias AwkPrint$i=$'awk \'{ print $"$i"; }\''"
done

Diff() { diff --color=always "$@" | less -r; }
DisplayFilesConcatenated() { xargs tail -n +1 | sed "s|==>|\n\n\n\n\n$1==>|; s|<==|<==\n|" | $EDITOR -; }
FileSizeCreate() { head -c "$1" /dev/urandom >"$2"; } # 範例：FileSizeCreate 1GB /tmp/foo
FindLinesJustInFirstFile() { comm -23 <(sort "$1") <(sort "$2"); }
FindSortDate() { find "$@" -printf "%T@ %Tc %p\n" | sort -nr; }
GetProcessUsingPort() { fuser $1/tcp 2>&1 | grep -oE '[0-9]*$'; }
GetProcessUsingPortAndKill() { fuser $1/tcp 2>&1 | grep -oE '[0-9]*$' | xargs -I {} kill {}; }
KillPsAux() { awk '{ print $2 }' | xargs -I{} kill "$@" {}; }
LsofDir() { lsof +D $1; } # 它使用 `+` 而非 `-`
LsofNetwork() { lsof -i; }
LsofPort() { lsof -i TCP:$1; }
LsofProcess() { lsof -p $1; } # 它預期接收 PID
RandomFile() { find "$1" -type f | shuf -n 1; }
RandomLine() { sort -R "$1" | head -n 1; }
# 不會包含 `'`，所以可以用單引號包住產生的文字
RandomStrGenerator() {
  tr -dc 'A-Za-z0-9!"#$%&()*+,-./:;<=>?@[\]^_`{|}~' </dev/urandom | head -c "$1"
  echo
}
SedLines() { if [ "$#" -eq 1 ]; then sed -n "$1,$1p"; else sed -n "$1,$2p"; fi; }
SortJSON() { cat "$1" | jq -S | sponge "$1"; }
TopCPU() {
  ps aux | head -1
  ps aux | sort -nr -k 3 | head ${@:--n 10}
}
TopMemory() {
  ps aux | head -1
  ps aux | sort -nr -k 4 | head ${@:--n 10}
}
USBClone() {
  if [ -z "$I" ] || [ -z "$O" ]; then
    echo "缺少參數"
    return
  fi
  dd if=$I of=$O bs=1G count=10 status=progress
} # 範例：I=/dev/sdb O=/dev/sdc USBClone

Vidir() { vidir -v -; } # 要移除檔案就刪除相關行
VidirFind() { find $@ | sort -V | vidir -v -; }
VisudoUser() { sudo env EDITOR=vim visudo -f /etc/sudoers.d/$1; }
alias ClipboardSSHSend="clipboard_ssh send"
alias HostClipboardSSH="clipboard_ssh host"

alias Vpn='(cd ~/development/environment && bash src/scripts/misc/vpn.sh)'

alias UnameKernel='uname -r'

alias UtilityFor='for i in $(seq 0 5); do echo $i ; done'

FfmpegSubsList() {
  test -n "$1" || { echo "缺少影片路徑" && return 1; }
  nix-shell -p ffmpeg \
    --run "ffprobe -i $1 -show_entries stream=index:stream_tags=language -select_streams s -of compact=p=0:nk=1 -v quiet"
}

FfmpegSubs() {
  test -n "$1" || { echo "缺少影片路徑" && return 1; }
  nix-shell -p ffmpeg --run "ffmpeg -i $1 -map 0:s:${2:-0} ${3:-$1}.srt"
}

FfmpegAudioMp3() {
  test -n "$1" || { echo "缺少影片路徑" && return 1; }
  nix-shell -p ffmpeg --run "ffmpeg -i $1 -q:a 0 -map a $1.mp3"
}

# 接收管道文字的跨平台函式（包括遠端 VM）
ClipboardCopyPipe() {
  read INPUT
  if [ -z "$INPUT" ]; then return; fi
  if ! type clipboard_ssh >/dev/null 2>&1 || [ -z "$(Ports | grep 2030 || true)" ]; then
    if [ -n "$(uname -a | grep Darwin || true)" ]; then
      echo "$INPUT" | pbcopy
    elif type wl-copy >/dev/null 2>&1; then
      echo "$INPUT" | wl-copy
    else
      echo "$INPUT" | xclip -selection clipboard
    fi
  else
    echo "$INPUT" | clipboard_ssh send
  fi
}

# 使用 ClipboardCopyPipe 和 bitwarden 的別名範例
alias BWAliasExample=$'bw list items --search myapp | jq \'.[0].login.password\' -r | ClipboardCopyPipe'

alias SSHAgent='eval `ssh-agent`'
SSHGeneratePemPublicKey() {
  FILE=$1
  ssh-keygen -f "$FILE" -e -m pem
}
SSHGenerateStrongKey() {
  FILE="$1"
  ssh-keygen -t ed25519 -f "$FILE"
}
alias SSHListLocalForwardedPorts='ps x -ww -o pid,command | ag ssh | grep --color=never localhost'
alias SSHDConfig='sudo sshd -T'
SSHListConnections() { sudo netstat -tnpa | grep 'ESTABLISHED.*sshd'; }

# 手動加入有逾時時間的金鑰範例
SSHExampleConfigure() {
  if [ -n "$(ssh-add -L | grep some_key || true)" ]; then return; fi

  eval $(ssh-agent)
  ssh-add -t 1h ~/.ssh/some_key
}

alias lang='b ~/development/environment/src/scripts/misc/lang.sh'

alias AliasesReload='source ~/.shell_aliases'
alias FDisk='sudo fdisk /dev/sda'
alias FilterLeaf=$'sort -r | awk \'a!~"^"$0{a=$0;print}\' | sort'
alias FlatpackInit='flatpak remote-add --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo'
alias FormatProto='clang-format -i'
alias HierarchyManual='man hier'
alias IPPublic='curl ifconfig.co'
alias IPLocal=$'ifconfig -a | ag "inet\\b" | ag -v " 127" | awk \'{ print $2; }\' | sort'
alias LastColumn="awk '{print "'$NF'"}'"
alias PathShow='echo $PATH | tr ":" "\n" | sort | uniq | less'
alias Provision="(cd ~/development/environment && bash src/main.sh)"
alias ProvisionUpdate="(cd ~/development/environment && IS_PROVISION_UPDATE=1 bash src/main.sh)"
alias PsTree='pstree -s'
alias RsyncDelete='rsync -rhv --delete' # 記得在來源結尾加斜線（目的地無所謂）
alias ShellChangeToBash='chsh -s /bin/bash; exit'
alias SocketSearch='sudo ss -lntup'
alias SyncProvisionCustom='(cd ~/development/environment && bash src/scripts/copy_custom.sh)'
alias TreeDir='tree -d'
alias Visudo='sudo env EDITOR=vim visudo'
alias Xargs='xargs -I{} '
alias YoutubeChooseResolution='yt-dlp -f ' # 例如：YoutubeChooseResolution 12 https://...
alias YoutubeResolutions='yt-dlp -F '
alias YoutubeSubtitles='yt-dlp --all-subs --skip-download'

alias CrontabUser='crontab -e'
alias CrontabRoot='sudo EDITOR=vim crontab -e'

alias Headers='curl -I' # 例如：Headers google.com
if type nix >/dev/null 2>&1; then
  if [ -n "$(uname -a | ag Darwin || true)" ]; then
    alias Ports=$"SudoNix netstat -anvp tcp | awk 'NR<3 || /LISTEN/' | awk '{ print \$4 }'"
  else
    alias Ports='SudoNix netstat -tulanp | grep LISTEN'
  fi
else
  alias Ports='lsof -iTCP -sTCP:LISTEN -n -P'
fi
alias NetstatConnections='netstat -nputw'
alias AnsiColorsRemove="sed 's/\x1b\[[0-9;]*m//g'"

alias TK='tmux kill-server'
KillAllTmux() {
  (
    killall /usr/bin/tmux || true
    killall tmux || true
    killall $(which tmux) || true
  ) >/dev/null 2>&1
  ps aux | grep tmux | grep -v grep | awk '{print $2}' | xargs -I{} kill {}
}
TA() {
  tmux -L "$(basename $PWD)" attach
}

# 這些別名保留 nix shell 環境
TW() { tmux new-window -e "IN_NIX_SHELL=$IN_NIX_SHELL"; }
TP() { tmux split-window -e "IN_NIX_SHELL=$IN_NIX_SHELL"; }

NmapLocal() {
  # https://github.com/nmap/nmap
  THIRD_NUM=${1:-1}
  nix-shell -p nmap --run "sudo --preserve-env=PATH env  nmap -sn '192.168.$THIRD_NUM.0/24'" >/tmp/nmap-result
  sudo chown $USER /tmp/nmap-result
  sed -i "s|Nmap|\nNmap|" /tmp/nmap-result
  less /tmp/nmap-result
}

WorktreeClone() {
  git clone --bare "$1" .bare
  echo "gitdir: ./.bare" >.git
}

n() {
  NOW=$SECONDS
  bash "$HOME"/development/environment/src/scripts/misc/n.sh $@
  AFTER=$SECONDS
  PASSED=$(($AFTER - $NOW))

  if [ $PASSED -lt 2 ] && [ ! -f "$HOME"/development/environment/project/.config/gui-cursor ] &&
    [ ! -f "$HOME"/development/environment/project/.config/gui-vscode ]; then
    builtin fg
  fi
}

CursorSessions() {
  local transcript id name

  for transcript in "$HOME"/.cursor/projects/*/agent-transcripts/*/*.jsonl; do
    [ -f "$transcript" ] || continue

    id="$(basename "${transcript%.jsonl}")"
    name="$(
      jq -r '
        select(.role == "user")
        | .message.content[]?
        | select(.type == "text")
        | .text
      ' "$transcript" |
        awk '/<user_query>/{getline; print; exit} !/^<timestamp>/{print; exit}'
    )"
    name="${name:0:70}"
    printf '%s\t%s\n' "$id" "${name:-<未命名>}"
  done | column -ts $'\t' | less
}

ConfigProvisionList() {
  INITIAL_SHA=$(find ~/development/environment/project/.config -type f | sort -V | sha256sum | awk '{print $1}')
  provision_choose_config $@ || return
  AFTER_SHA=$(find ~/development/environment/project/.config -type f | sort -V | sha256sum | awk '{print $1}')
  # 沒有變更就停止
  if [ "$INITIAL_SHA" = "$AFTER_SHA" ]; then return; fi

  if type nix >/dev/null 2>&1; then
    RebuildNix && Provision
  else
    Provision
  fi
}

alias ConfigProvisionListFzf='ConfigProvisionList fzf'

alias HomeManagerInitFlake='nix run home-manager/release-26.05 -- init'
alias HomeManagerDeleteGenerations='home-manager expire-generations "-1 second"'

if type nix >/dev/null 2>&1; then
  alias di='SudoNix dua interactive'

  alias EnvironmentNixShell='nix develop $HOME/development/environment#environment --command zsh'

  alias NixFlakeUpdateInput='nix flake update' # NixFlakeUpdateInput ghostty
  alias NixListChannels='nix-channel --list'
  alias NixListGenerations="nix-env --list-generations"
  alias NixListPackages='nix-env --query "*"'
  alias NixRemovePackage='nix-env -e'
  alias NixReplPkgs="nix repl --expr 'import <nixpkgs>{}'"
  alias NixReplFlake='nix repl --expr "builtins.getFlake \"$PWD\""'
  alias NixDevelopPath='nix develop path:$(pwd)' # 也可以只運行指令: `NixDevelopPath -c cargo build`

  # 可以用呢個指令快速搵到 Wi-Fi：`nmcli device wifi show-password`
  # 將 USB 裝置改成兩個分割區（請先將 /dev/sdX 換成正確裝置）：
  # sudo parted /dev/sdX --script \
  #   mklabel gpt \
  #   mkpart primary fat32 1MiB 1025MiB \
  #   set 1 esp on \
  #   mkpart primary ext4 1025MiB 100%
  # sudo mkfs.vfat -F 32 -n BOOT /dev/sdX1
  # sudo mkfs.ext4 /dev/sdX2
  # sudo mount /dev/sdX2 /mnt && sudo mkdir -p /mnt/boot && sudo mount /dev/sdX1 /mnt/boot
  alias NixBuildISO="bash -c '(cd ~/development/environment && sudo --preserve-env nixos-install --impure --root /mnt --flake .#iso-installer-barebones --no-root-passwd)'"
  # 安裝完成後執行：sudo umount -R /mnt && sync

  # 如果正常安裝程式冇問題，可以使用呢個
  alias NixBuildISONormal="bash -c '(cd ~/development/environment && nix build --impure .#nixosConfigurations.iso-installer.config.system.build.isoImage)'"

  alias NixWhyDepends='nix why-depends'
  alias NixSearch='nix search nixpkgs'
  alias NixRun='nix run nixpkgs#'

  NixFindPointersToFile() {
    ITEM="$1"
    if [ -z "$(echo $ITEM | grep -F /nix/store || true)" ]; then
      ITEM="/nix/store$ITEM"
    fi
    sudo find -L /home -samefile $ITEM 2>/dev/null
  }

  alias Nix_FileEval='nix-instantiate --eval'
  alias Nix_EnvInstallPackage='nix-env -iA'

  NixUpdateChannel() {
    if type jq >/dev/null 2>&1; then
      UNSTABLE_REV="$(cat ~/development/environment/flake.lock | jq -r '.nodes.unstable.locked.rev')"
      if [ ! -f ~/.check-files/nix-channel ] || [ -z "$(cat ~/.check-files/nix-channel | grep $UNSTABLE_REV || true)" ]; then
        echo "不穩定版修訂：$UNSTABLE_REV"
        nix-channel --remove nixpkgs || true
        nix-channel --add "https://github.com/NixOS/nixpkgs/archive/$UNSTABLE_REV.tar.gz" nixpkgs
        nix-channel --update
        nix-channel --list
        echo "$UNSTABLE_REV" >~/.check-files/nix-channel
      fi
    fi
  }

  NixShell() {
    nix-shell -p $@ --command zsh
  }

  NixClearSpaceOnly() {
    nix-collect-garbage -d
  }

  ClearSpace() {
    if [ -n "$(ps aux | ag 'tmux[ ]new-session')" ]; then
      echo "您應該先停止 tmux，這樣就不會開啟 nix shell"
      return
    fi

    if [ -n "$(ps aux | grep 'nvim' | grep -v 'grep')" ]; then
      echo "你應該先停止nvim"
      return
    fi

    echo "你應該先停止docker容器"
    read "?你呼叫這個函數了嗎 'NixGCRootsDelete'?。 按 ctrl-c 停止。 "

    sudo echo ''

    RebuildNix

    sudo rm -rf ~/.cache/composer
    sudo rm -rf ~/.cache/go-build
    sudo rm -rf ~/.cache/yarn
    sudo rm -rf ~/.completions
    sudo rm -rf ~/.go-workspace
    sudo rm -rf ~/.gradle
    sudo rm -rf ~/.local/share/nvim
    sudo rm -rf ~/.local/state/nvim
    sudo rm -rf ~/.npm
    sudo rm -rf ~/go
    sudo rm -rf ~/nix-dirs

    NixClearSpaceOnly

    if [ -z "$(cd ~/development/environment && git --no-pager diff HEAD -- src/project_templates/web_apps)" ]; then
      (cd ~/development/environment &&
        sudo rm -rf src/project_templates/web_apps &&
        git checkout -- src/project_templates/web_apps)
    fi

    if type docker >/dev/null 2>&1; then
      docker network prune -f || true
      docker system prune -af || true
      docker volume prune -f || true
    fi

    if type podman >/dev/null 2>&1; then
      podman kill $(podman ps -q)
      podman system prune -af || true
    fi

    nvim --headless "+Lazy! sync" +qa

    RebuildNix && Provision

    echo '開發環境清理'
  }

  NixGCRoots() {
    if [ -n "$1" ] && [ -n "$(echo $1 | grep .)" ]; then
      nix-store --gc --print-roots 2>&1 | ag -v removing | ag -v censored | awk '{ print $1; }' |
        ag $1 | xargs -I{} rm -rf {}
    fi

    nix-store --gc --print-roots 2>&1 | ag -v removing | ag -v censored | awk '{ print $1; }'
  }
  alias NixGCRootsDelete="bash ~/development/environment/src/scripts/toolbox/nix_garbage_collector_roots.sh -"

  NixListShellPkgs() {
    echo $PATH | tr ':' '\n' | ag '/nix/store' | sed 's|^[^-]*-||' | sort | sed 's|-[.0-9]*/bin||' | uniq | l
  }

  NixListReferrers() {
    # 從 dua 結果複製時很有用
    ITEM="$1"
    if [ -z "$(echo $ITEM | grep -F /nix/store || true)" ]; then
      ITEM="/nix/store$ITEM"
    fi
    nix-store --query --referrers $ITEM
  }

  NixListClosure() {
    # 從 dua 結果複製時很有用
    ITEM="$1"
    if [ -z "$(echo $ITEM | grep -F /nix/store || true)" ]; then
      ITEM="/nix/store$ITEM"
    fi
    nix-store --query --referrers-closure $ITEM
  }

  NixPathInfo() {
    # 從 dua 結果複製時很有用
    ITEM="$1"
    if [ -z "$(echo $ITEM | grep -F /nix/store || true)" ]; then
      ITEM="/nix/store$ITEM"
    fi
    nix path-info -Sh $ITEM
  }

  NixEnvironmentUpgrade() {
    if [ -n "$(ps aux | ag 'tmux[ ]new-session')" ]; then
      echo "您應該先停止 tmux，這樣就不會開啟 nix shell"
      return
    fi
    cd ~/development/environment/src/project_templates/web_apps/tooling
    npm upgrade --save --force
    cd ~/development/environment
    RustUpdateProvisionPackages
    nix flake lock --update-input nixpkgs
    nix flake lock --update-input unstable
    nix flake lock --update-input home-manager
    nix flake lock --update-input flake-utils
    nix flake lock --update-input ghostty
    rm -rf ~/.check-files/nix-channel
    NixUpdateChannel
    bash ~/development/environment/src/scripts/toolbox/nix_sync_input.sh ALL

    echo "其他手動更新:"
    grep -r '@upgrade' nix # @TODO: 透過取得最後的 git sha 自動升級它們

    echo "環境升級了，現在可以清理GC、清理空間了"
  }

  # 該空間對於運行其他別名（不僅僅是 Nix 二進位）也很重要
  # https://linuxhandbook.com/run-alias-as-sudo/
  alias SudoNix='sudo --preserve-env=PATH env '

  alias ProvisionNix="(RebuildNix && Provision)"

  # 由於是通用命令而有不同的前綴
  RebuildNix() {
    if [ -f /etc/os-release ] && [ -n "$(cat /etc/os-release | grep nixos || true)" ]; then
      if [ ! -f /etc/nixos/configuration.nix ]; then
        echo "略過 nixos-rebuild"
        return 0
      fi
      # 它需要 --impure 標誌，因為它導入/etc/nixos/configuration.nix配置
      local NIXOS_REBUILD_ARGS=(
        switch
        --show-trace
        --flake "path:$HOME/development/environment"
        --impure
      )
      sudo echo ''
      if [ "$NO_NOM" = "1" ]; then
        (cd ~/development/environment &&
          sudo nixos-rebuild "${NIXOS_REBUILD_ARGS[@]}")
      else
        (cd ~/development/environment &&
          sudo nixos-rebuild \
            "${NIXOS_REBUILD_ARGS[@]}" \
            --log-format internal-json -v 2>&1 | nom --json)
      fi
    fi

    if type home-manager >/dev/null 2>&1; then
      NixUpdateChannel
      # 現在需要 --impure 來讀取配置
      home-manager switch --impure --show-trace --flake ~/development/environment/
    fi
  }

  # # 要修補二進制檔案的直譯器路徑，例如「foo」：
  # patchelf --set-interpreter /usr/lib64/ld-linux-aarch64.so.1 ./foo
  # # 要讀取目前的直譯器：
  # readelf -a ./foo | grep interpreter
  # # 要列印動態函式庫：
  # ldd -v ./foo
  # # 要找出需要修補的函式庫
  # ldd ./foo | grep 'not found'
  # # 要在 NixOS 找直譯器
  # cat $NIX_CC/nix-support/dynamic-linker
  # # 要列出所需的動態函式庫
  # patchelf --print-needed ./foo

  NixFormat() {
    if [ -n "$1" ]; then
      alejandra $@
      return
    fi
    alejandra ./**/*.nix
  }

  alias Nu='nix-shell -p nushell --command nu'
else
  alias di='dua interactive'
fi

if type vegeta >/dev/null 2>&1; then
  VegetaAttack() {
    # 使用範例：VegetaAttack -rate=100 -duration=10s -targets=targets.txt
    vegeta attack $@ | tee /tmp/vegeta-results.bin | vegeta report
  }
  alias VegetaDocs='echo https://www.scaleway.com/en/docs/tutorials/load-testing-vegeta/'
fi

DockerEnvironment() {
  bash ~/development/environment/src/docker_environment/run.sh
}

DockerEnvironmentAlacritty() {
  START_SCRIPT='alacritty -v --config-file '$HOME'/.config/alacritty/alacritty.yml -e bash -c ". /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh && zsh"' \
    bash src/docker_environment/run.sh
}

if type ruby >/dev/null 2>&1; then
  if [ ! -f ~/development/environment/project/.config/ruby_system ]; then
    mkdir -p "$HOME/.local/gems"
    export GEM_HOME="$HOME/.local/gems"
    export GEM_PATH="$GEM_HOME"
    export PATH="$GEM_HOME/bin:$PATH"
  fi
fi

if type kubectl >/dev/null 2>&1; then
  source <(kubectl completion zsh)
  alias k=kubectl

  if [ -f ~/.kube-remote/config ]; then
    kr() { KUBECONFIG=$HOME/.kube-remote/config kubectl $@; }
    # 用 kubectl 完成
    source <(kubectl completion zsh | sed 's/\bkubectl\b/kr/g')
  fi
fi

if type helm >/dev/null 2>&1; then
  source <(helm completion zsh)
fi

if type magick >/dev/null 2>&1; then
  ImageConvertWebpPng() { magick "$1" "${1%.*}.png"; }
fi

if type pkg-config >/dev/null 2>&1; then
  PkgConfigPath() {
    PKG_CONFIG_PATH=$(pkg-config --variable pc_path pkg-config)
    echo $PKG_CONFIG_PATH | tr ':' '\n'
  }
  alias PkgConfigList='pkg-config --list-all'
  alias PkgConfigGTKVersion='pkg-config --modversion gtk4'
fi

if type ps_mem >/dev/null 2>&1; then
  alias MemoryPS='sudo --preserve-env=PATH ps_mem | less'
fi

alias UpdateBootstrap='n $BOOTSTRAP_FILE'
alias TmuxNotesPane="tmux split-window -h zsh -c 'cd ~/development/notes && zsh'"

if type pyenv >/dev/null 2>&1; then
  alias PyEnvList='pyenv install --list'
  alias PyEnvVersions='pyenv versions'
fi

NoteBranch() {
  NOTES_TICKET_PREFIX=""
  if [ ! -f $PROVISION_CONFIG/notes_ticket_prefix ]; then
    echo "缺少 $PROVISION_CONFIG/notes_ticket_prefix"
    return
  fi
  NOTES_TICKET_PREFIX=$(cat $PROVISION_CONFIG/notes_ticket_prefix)
  if [ -z "$NOTES_TICKET_PREFIX" ]; then
    echo "缺少 $PROVISION_CONFIG/notes_ticket_prefix"
    return
  fi

  BRANCH_NAME=$(git branch --show-current)

  if [ -z "$(echo $BRANCH_NAME | grep "^$NOTES_TICKET_PREFIX""-[0-9]*" || true)" ]; then
    if [ -z "$(echo $BRANCH_NAME | grep "NO-TICKET_" || true)" ]; then
      echo "分支名稱不符合格式"
      return
    fi
  fi

  FILE_NAME="~/development/notes/tasks/$BRANCH_NAME.md"

  if [ ! -f $FILE_NAME ]; then
    echo '- `$BRANCH_NAME`' >$FILE_NAME
  fi

  tmux split-window -h zsh -c "cd ~/development/notes && zsh -c 'nvim $FILE_NAME'"
}

P12Info() {
  FILE_PATH="$1"
  FILE_PASS="$2"
  if [ -z "$FILE_PATH" ] || [ -z "$FILE_PASS" ]; then
    echo "缺少參數"
    echo "用法：P12Info <file_path> <file_pass>"
    return
  fi
  openssl pkcs12 -legacy -in "$FILE_PATH" -nodes -passin pass:"$FILE_PASS" |
    openssl x509 -noout -subject
}

ShellSource() {
  IS_MAC=$(uname -a | ag Darwin || true)
  if [ -n "$IS_MAC" ]; then
    . ~/.zshrc
    return
  fi

  if [ -n "$(cat /etc/passwd | grep $USER | awk -F: '{print $7}' | grep zsh || true)" ]; then
    . ~/.zshrc
  elif [ -f ~/.bashrc ]; then
    . ~/.bashrc
  fi
}

if type hyprctl >/dev/null 2>&1; then
  alias HyprlandClients='hyprctl clients' # 呢個指令會列出窗口
fi

if type mogrify >/dev/null 2>&1; then
  alias ImageResize='mogrify -resize' # 例如：ImageResize 50% image1.jpg
  alias ImageRotate='mogrify -rotate' # 例如：ImageRotate 90 image1.jpg
fi

if type lscpu >/dev/null 2>&1; then
  alias CPUInfo='lscpu | less'
fi

if type yq >/dev/null 2>&1; then
  alias YQ='yq -C | less -R'
fi

if type aws >/dev/null 2>&1; then
  alias AWSEC2ListInstances="aws ec2 describe-instances --query 'Reservations[*].Instances[*].{InstanceId:InstanceId, State: State.Name, PublicDnsName:PublicDnsName, Volumes:BlockDeviceMappings[*].Ebs.VolumeId}' --output table"
  alias AWSEC2ListLaunchTemplates="aws ec2 describe-launch-templates --output table"
  alias AWSEC2ListVolumes="aws ec2 describe-volumes --output table"
  alias AWSEC2TerminateInstances="aws ec2 terminate-instances --instance-ids"

  AWSEC2CreateWorkstation() {
    if [ -z "$1" ]; then
      echo "缺少 AvailabilityZone"
    fi
    aws ec2 run-instances --launch-template 'LaunchTemplateId=lt-09ba1f53d219fe756,Version=1' --placement "AvailabilityZone=$1"
  }

  AWSEC2AttachVolumeToInstance() {
    aws ec2 attach-volume --volume-id $1 --instance-id $2 --device /dev/sdf
  }

  AWSEC2Prepare() {
    VOLUME_ID="$(aws ec2 describe-volumes --output json | jq -r '.Volumes[] | select(.State == "available") | .VolumeId')"
    INSTANCES="$(aws ec2 describe-instances --query 'Reservations[*].Instances[*].{InstanceId:InstanceId, State: State.Name, PublicDnsName:PublicDnsName, Volumes:BlockDeviceMappings[*].Ebs.VolumeId}' --output json)"
    INSTANCE_ID=$(echo "$INSTANCES" | jq -r '.[][] | select(.State == "running") | .InstanceId' | head -n 1)
    if [ -n "$VOLUME_ID" ]; then
      VOLUMES=$(echo "$INSTANCES" | jq -r '.[][] | select(.State == "running") | .Volumes[]')
      if [ -n "$INSTANCE_ID" ] && [ -z "$(echo $VOLUMES | grep $VOLUME_ID || true)" ]; then
        echo "將卷 $VOLUME_ID 附加到實例 $INSTANCE_ID"
        aws ec2 attach-volume --volume-id $VOLUME_ID --instance-id $INSTANCE_ID --device /dev/sdf
      fi
    fi
    if [ -n "$INSTANCE_ID" ]; then
      PUBLIC_DNS=$(echo "$INSTANCES" | jq -r '.[][] | select(.State == "running") | .PublicDnsName' | head -n 1)
      if [ -n "$PUBLIC_DNS" ]; then
        echo "連接到實例 $INSTANCE_ID ($PUBLIC_DNS)"
        cat $HOME/.ssh/config | sed "/workstation$/{n;s/ec2.*/$PUBLIC_DNS/;}" | sponge $HOME/.ssh/config
      fi
    fi
    scp $HOME/development/environment/src/os/debian/install_remote_env_aws.sh admin@workstation:
    ssh -qt admin@workstation 'bash install_remote_env_aws.sh'
    scp $HOME/development/environment/src/os/debian/install_remote_env_aws.sh workstation:
    ssh -qt workstation 'bash install_remote_env_aws.sh'
  }

  AWSCredsEncrypt() {
    if [ ! -d $HOME/.aws ]; then
      echo "缺少 $HOME/.aws" && return
    fi

    (cd $HOME && tar -cf - .aws | age -a -p >$HOME/.aws.enc && rm -rf .aws) || return
    echo "加密咗入去 $HOME/.aws.enc"
  }
  AWSCredsDecrypt() {
    if [ ! -f $HOME/.aws.enc ]; then
      echo "缺少 $HOME/.aws.enc" && return
    fi

    (cd $HOME && age -d $HOME/.aws.enc | tar -xvf -) || return
    echo "解密咗入去 $HOME/.aws"
  }
fi

2FAEncrypt() {
  if [ ! -f ~/.2fa ]; then
    echo "缺少 ~/.2fa" && return
  fi
  cat ~/.2fa | age -e -a -p >~/.2fa.age && rm ~/.2fa
}

2FADecrypt() {
  if [ ! -f ~/.2fa.age ]; then
    echo "缺少 ~/.2fa.age" && return
  fi
  cat ~/.2fa.age | age -d >~/.2fa && rm ~/.2fa.age
}

2FAAdd() {
  if [ -z "$1" ]; then
    echo "缺少參數" && echo "用法: 2FAAdd <name>" && return
  fi
  2fa -add $1
}

if type mise >/dev/null 2>&1; then
  alias MiseListAvailableTools='mise plugins list-all'
  alias MiseListAvailableVersions='mise ls-remote' # MiseListAvailableVersions ruby
fi

Encrypt() {
  if [ -n "$(echo "$1" | grep "\.age" || true)" ]; then
    echo "檔案已經係 .age"
    return
  fi
  cat "$1" | age -a -p -e >"$1".age
}

Decrypt() {
  PATH_WITHOUT_AGE="${1%.age}"
  cat "$1" | age -d >"$PATH_WITHOUT_AGE"
}

ta() {
  SOCKET_NAME="${1:-}"
  if [ -z "$SOCKET_NAME" ]; then
    SOCKET_NAME=$(ss -x -l | grep "tmux" | awk '{ print $5; }' | sed "s|/tmp/tmux-$(id -u)/||" | ag -v default | head)
  fi

  if [ -z "$SOCKET_NAME" ]; then
    tmux attach
  else
    tmux -L "$SOCKET_NAME" attach
  fi
}

if [ -d "$HOME"/go/bin ]; then
  export PATH="$HOME/go/bin:$PATH"
fi

if type xmllint >/dev/null 2>&1; then
  alias XmlFormat='xmllint --format'
fi
oscopy() {
  local data
  if [ -t 0 ]; then
    data="$*"
  else
    data=$(cat)
  fi

  if [ -n "$TMUX" ]; then
    printf '%s' "$data" | tmux load-buffer -w -
  else
    local b64
    b64=$(printf '%s' "$data" | base64 | tr -d '\n\r')

    printf '\033]52;c;%s\007' "$b64"
  fi
}

SSHForward() {
  if [ "$#" -lt 2 ]; then
    echo "用法：ssh-forward <主機> <連接埠1> <連接埠2範圍> <連接埠3> ..."
    echo "範例：SSHForward user@remote 8080 9000-9005 3000"
    return 1
  fi

  local host="$1"
  shift         # 從參數列表中移除主機
  local args=() # 宣告陣列

  for item in "$@"; do
    # Zsh 原生正則表示式比對（將擷取群組儲存於 $match 陣列）
    if [[ "$item" =~ ^([0-9]+)-([0-9]+)$ ]]; then
      # Zsh 陣列從索引 1 開始
      local start="${match[1]}"
      local end="${match[2]}"

      for ((port = start; port <= end; port++)); do
        args+=("-L" "${port}:localhost:${port}")
      done
    # 檢查項目是否為單一有效連接埠
    elif [[ "$item" =~ ^[0-9]+$ ]]; then
      args+=("-L" "${item}:localhost:${item}")
    else
      echo "警告：已略過無效的連接埠或範圍：$item"
    fi
  done

  # 安全地展開陣列並執行 SSH 指令
  echo "正在轉送連接埠至 $host..."
  ssh -N "${args[@]}" "$host"
}

export RCLONE_PROGRESS=true

alias GeoInfo='curl -s ipinfo.io | jq .'
