#!/usr/bin/env bash
# Genera le classi di localizzazione da ogni file ARB.
#
#   tool/gen_l10n.sh            # tutti
#   tool/gen_l10n.sh decks      # solo lib/features/decks/l10n/decks_it.arb
#   tool/gen_l10n.sh core       # solo lib/core/l10n/core_it.arb
#
# Convenzione: <dir>/l10n/<nome>_it.arb  →  <dir>/l10n/generated/<nome>_l10n.dart
# con classe <Nome>L10n (es. decks → DecksL10n). I file generati si committano.
set -euo pipefail
cd "$(dirname "$0")/.."

gen() {
  local arb_dir="$1" name="$2"
  local class
  class="$(tr '[:lower:]' '[:upper:]' <<< "${name:0:1}")${name:1}L10n"
  flutter gen-l10n \
    --arb-dir="$arb_dir" \
    --template-arb-file="${name}_it.arb" \
    --output-localization-file="${name}_l10n.dart" \
    --output-class="$class" \
    --output-dir="$arb_dir/generated" \
    --no-nullable-getter \
    --suppress-warnings
  dart format "$arb_dir/generated" > /dev/null
  echo "ok: $class ($arb_dir)"
}

only="${1:-}"
if [[ -z "$only" || "$only" == "core" ]]; then
  gen lib/core/l10n core
fi
for arb in lib/features/*/l10n/*_it.arb; do
  name="$(basename "$arb" _it.arb)"
  if [[ -z "$only" || "$only" == "$name" ]]; then
    gen "$(dirname "$arb")" "$name"
  fi
done
