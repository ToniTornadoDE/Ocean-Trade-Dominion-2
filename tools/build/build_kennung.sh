#!/usr/bin/env bash
# Build-Kennung fuer den Web-Export (Host-Story 003, TR-messung-009).
#
# Die Kennung ist "<Git-Kurzhash, 7 Zeichen>-<UTC-Datum JJJJMMTT>" (16 Byte, Grenze 32).
# Sie wird als Projekteinstellung `linienwerk/build_kennung` in den Export geschrieben und
# ist zur Laufzeit ueber ProjectSettings.get_setting() lesbar (Story 005 liest sie).
# Der Export laeuft in einer Kopie des Projekts: project.godot im Repo bleibt unveraendert,
# denn override.cfg wird nicht in den Export uebernommen (geprueft, siehe Evidence-Eintrag).
#
# Aufruf:
#   tools/build/build_kennung.sh print                       Kennung ausgeben
#   tools/build/build_kennung.sh key                         Einstellungsschluessel ausgeben
#   tools/build/build_kennung.sh export <Preset> <Zieldatei> Preset headless exportieren
#                                                            (Zieldatei z. B. .../index.html)
# Umgebung: GODOT (Programm, Standard .godot-sdk/...), SOURCE_DATE_EPOCH (Datum der Kennung).
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
schluessel="linienwerk/build_kennung"
max_byte=32

kennung() {
  local hash datum epoch
  hash="$(git -C "$root" rev-parse --short=7 HEAD)" || { echo "kein Git-Stand lesbar" >&2; return 1; }
  epoch="${SOURCE_DATE_EPOCH:-$(date +%s)}"
  datum="$(date -u -d "@$epoch" +%Y%m%d)"
  local k="$hash-$datum"
  if [[ "$(printf '%s' "$k" | wc -c)" -gt "$max_byte" ]]; then
    echo "Kennung laenger als $max_byte Byte: $k" >&2
    return 1
  fi
  printf '%s\n' "$k"
}

exportieren() {
  local preset="${1:-}" ziel="${2:-}"
  if [[ -z "$preset" || -z "$ziel" ]]; then
    echo "Aufruf: build_kennung.sh export <Preset> <Zieldatei>" >&2
    return 2
  fi
  if ! grep -qxF "name=\"$preset\"" "$root/export_presets.cfg"; then
    echo "Preset nicht in export_presets.cfg: $preset" >&2
    return 2
  fi
  if grep -q '^\[linienwerk\]' "$root/project.godot"; then
    echo "project.godot hat schon einen Abschnitt [linienwerk]; die Kennung wuerde doppelt." >&2
    return 2
  fi
  local godot="${GODOT:-$root/.godot-sdk/Godot_v4.7.2-stable_linux.x86_64}"
  if [[ ! -x "$godot" ]]; then
    echo "Godot nicht gefunden oder nicht ausfuehrbar: $godot" >&2
    return 2
  fi
  local k work
  k="$(kennung)"
  work="$(mktemp -d)"
  trap 'rm -rf "$work"' RETURN
  tar -C "$root" --exclude=./.git --exclude=./.godot --exclude=./.godot-sdk --exclude=./.claude \
    --exclude=./docs --exclude=./design --exclude=./production --exclude=./prototypes \
    --exclude=./reports --exclude=./studio-tests --exclude=./.playwright-mcp -cf - . \
    | tar -C "$work" -xf -
  printf '\n[linienwerk]\n\nbuild_kennung="%s"\n' "$k" >> "$work/project.godot"
  mkdir -p "$(dirname "$ziel")"
  ziel="$(cd "$(dirname "$ziel")" && pwd)/$(basename "$ziel")"
  (cd "$work" && "$godot" --headless --path . --import >/dev/null 2>&1 || true)
  # Godot 4.7.2 stuerzt nach vollendetem Export gelegentlich beim Beenden ab (Signal, Exit > 128;
  # Smoke-Bericht Story 002). Massgeblich ist dann das Paket dieses Laufs: altes Paket vorher
  # entfernen, danach "savepack ... DONE" im Protokoll und ein neues .pck verlangen.
  local pck="${ziel%.*}.pck" log code=0
  rm -f "$pck"
  log="$work/export.log"
  (cd "$work" && "$godot" --headless --path . --export-release "$preset" "$ziel") >"$log" 2>&1 || code=$?
  if [[ "$code" -ne 0 ]]; then
    if [[ "$code" -gt 128 ]] && grep -q 'DONE.*savepack' "$log" && ! grep -q 'Project export for preset' "$log" && [[ -s "$pck" ]]; then
      echo "Hinweis: Godot endete nach dem Export mit Exit $code (Absturz beim Beenden); Paket ist vollstaendig." >&2
    else
      cat "$log" >&2
      return 1
    fi
  fi
  echo "Kennung $k im Export $preset ($ziel)"
}

case "${1:-}" in
  print) kennung ;;
  key) printf '%s\n' "$schluessel" ;;
  export) shift; exportieren "$@" ;;
  *) echo "Aufruf: build_kennung.sh print | key | export <Preset> <Zieldatei>" >&2; exit 2 ;;
esac
