#!/usr/bin/env bash
# Compatibility wrapper: older clones invoked ./config.sh to install.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
exec "${SCRIPT_DIR}/install.sh" "$@"
