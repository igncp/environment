#!/usr/bin/env bash

set -euo pipefail

. src/nvim/vim.sh
. src/nvim/root.sh
. src/nvim/lua.sh
. src/nvim/base.sh
. src/nvim/special_mappings.sh
. src/nvim/textobj.sh

provision_setup_nvim() {
  provision_setup_nvim_vim
  provision_setup_nvim_root
  provision_setup_nvim_lua
  provision_setup_nvim_base
  provision_setup_nvim_special_mappings
  provision_setup_nvim_textobj
}
