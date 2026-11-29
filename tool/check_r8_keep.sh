#!/usr/bin/env bash
# Controlla che R8 non abbia rimosso, nella build release, i costruttori
# senza argomenti dei ComponentRegistrar di ML Kit / Firebase Components.
# Sono istanziati per riflessione: senza costruttore ML Kit non si
# inizializza e l'OCR fallisce a ogni frame (InputImageConverterError).
#
# Uso: tool/check_r8_keep.sh [percorso usage.txt]
# (default: build/app/outputs/mapping/release/usage.txt, dopo
# `flutter build apk --release`).
set -euo pipefail

usage="${1:-build/app/outputs/mapping/release/usage.txt}"
if [[ ! -f "$usage" ]]; then
  echo "File non trovato: $usage (serve una build release con R8)" >&2
  exit 2
fi

removed=$(awk '
  /^[^ ]/ { cls = $0; sub(/:$/, "", cls) }
  /^    public void <init>\(\)$/ { print cls }
' "$usage" | grep -E 'Registrar$' || true)

if [[ -n "$removed" ]]; then
  echo "R8 ha rimosso il costruttore di questi registrar:" >&2
  echo "$removed" >&2
  echo "Aggiungi una regola -keep { public <init>(); } in android/app/proguard-rules.pro" >&2
  exit 1
fi
echo "OK: costruttori dei ComponentRegistrar conservati."
