#!/usr/bin/env bash
# Rigenera freezed / json_serializable / drift e le localizzazioni.
# I file generati si committano (le worktree non devono rigenerarli).
set -euo pipefail
cd "$(dirname "$0")/.."
dart run build_runner build --delete-conflicting-outputs
tool/gen_l10n.sh
