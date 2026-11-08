#!/usr/bin/env bash

set -euo pipefail

provision_setup_hashi() {
  if [ ! -f $PROVISION_CONFIG/hashi ]; then
    return
  fi

}
