#!/usr/bin/env bash
# The installer moved to install.sh at the top of the repository. This runs it for old links.
set -euo pipefail
[ -z "${TRANSFER_DEST:-}" ] || export DEST="$TRANSFER_DEST"
curl -fsSL https://raw.githubusercontent.com/shreeve/transfer/main/install.sh | bash -s -- "$@"
