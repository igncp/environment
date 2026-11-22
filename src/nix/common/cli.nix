{unstable-pkgs}: {
  pkgs-list = with unstable-pkgs; [
    act # https://github.com/nektos/act
    age # https://github.com/FiloSottile/age
    alejandra # https://github.com/kamadorueda/alejandra
    bash
    bat # https://github.com/sharkdp/bat
    bc
    ccls # https://github.com/MaskRay/ccls
    cmus # https://github.com/cmus/cmus
    coreutils-full
    curl
    d2 # https://github.com/terrastruct/d2
    difftastic # https://github.com/Wilfred/difftastic
    dua # https://github.com/Byron/dua-cli
    entr # https://github.com/eradman/entr
    fastfetch # https://github.com/fastfetch-cli/fastfetch
    fd # https://github.com/sharkdp/fd
    fzf # https://github.com/junegunn/fzf
    gh # https://github.com/cli/cli
    git
    git-crypt # https://github.com/AGWA/git-crypt
    git-extras
    git-lfs
    gnugrep
    gnupg
    gnused
    go-2fa
    gum # https://github.com/charmbracelet/gum
    htop
    imagemagick # `mogrify`
    jq # https://github.com/jqlang/jq
    jujutsu # https://github.com/jj-vcs/jj
    keepassxc # https://github.com/keepassxreboot/keepassxc
    killall
    less
    libxml2 # 提供 xmllint
    lsof # https://github.com/lsof-org/lsof
    mise # https://github.com/jdx/mise.git
    moreutils
    neovim # https://github.com/neovim/neovim
    neovim-remote # https://github.com/mhinz/neovim-remote.git
    newsboat # https://github.com/newsboat/newsboat
    nh # https://github.com/nix-community/nh
    nil # https://github.com/oxalica/nil
    nix-output-monitor # https://github.com/maralorn/nix-output-monitor
    nodejs
    patchelf
    pkg-config
    poppler # `pdftotext`
    procps # https://gitlab.com/procps-ng/procps
    pstree
    rclone # https://github.com/rclone/rclone
    ripgrep # https://github.com/BurntSushi/ripgrep
    rsync # https://github.com/WayneD/rsync
    sad # https://github.com/ms-jpq/sad
    scc # https://github.com/boyter/scc
    sd # https://github.com/chmln/sd
    shfmt # https://github.com/mvdan/sh
    sops # https://github.com/getsops/sops
    ssh-to-age # https://github.com/Mic92/ssh-to-age
    statix # https://github.com/oppiliappan/statix.git
    taskwarrior3 # https://github.com/GothenburgBitFactory/taskwarrior
    tldr # https://github.com/tldr-pages/tldr
    tree
    tree-sitter
    unison # https://github.com/bcpierce00/unison
    usql
    wget
    which # Arch Linux 預設未提供
    wireshark # https://gitlab.com/wireshark/wireshark
    yq # https://github.com/mikefarah/yq
    yt-dlp # https://github.com/yt-dlp/yt-dlp
    zoxide # https://github.com/ajeetdsouza/zoxide
    lua-language-server
    tmux
  ];
}
