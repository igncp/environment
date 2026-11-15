mkdir -p ~/.config/i3blocks

sed "s|/etc/provision/i3blocks|$HOME/development/environment/src/scripts/misc/i3blocks|g" \
  "$HOME/development/environment/src/config-files/i3blocks-config" \
  >~/.config/i3blocks/config
