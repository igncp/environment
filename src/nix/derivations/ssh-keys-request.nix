{
  pkgs,
  keys,
}:
pkgs.writeShellScriptBin "ssh-keys-request" ''
  SSH_ENV="$HOME/.ssh-agent-environment"

  if [ -f "$SSH_ENV" ]; then
    . "$SSH_ENV" >/dev/null
    for SSH_KEY_PATH in ${pkgs.lib.escapeShellArgs keys}; do
      if [ -f "$SSH_KEY_PATH" ]; then
        KEY_FINGERPRINT=$(
          ${pkgs.openssh}/bin/ssh-keygen -lf "$SSH_KEY_PATH" 2>/dev/null |
            ${pkgs.gawk}/bin/awk '{print $2}'
        )
        if [ -n "$KEY_FINGERPRINT" ] &&
          ! ${pkgs.openssh}/bin/ssh-add -l |
          ${pkgs.gnugrep}/bin/grep -q "$KEY_FINGERPRINT"; then
          echo "添加 SSH 密鑰：$SSH_KEY_PATH"
          ${pkgs.openssh}/bin/ssh-add "$SSH_KEY_PATH"
        fi
      fi
    done
  fi

  export RCLONE_PROGRESS=true
''
