#!/usr/bin/env bash
# Web-Build nach ADR-0012 §1: ein Preset headless exportieren, vorkomprimieren, Groessen melden.
#
# Aufruf:
#   tools/build/web-build.sh [--sauber] <spieler|messbau|testbau>
#
#   --sauber   Export aus einem Auszug von HEAD (git archive) statt aus der Arbeitskopie.
#              Pflicht fuer jeden Build, der oeffentlich ausgeliefert wird: Die Build-Kennung
#              nennt den Git-Stand HEAD, und nur so enthaelt der Export genau diesen Stand.
#              Ohne --sauber exportiert das Skript die Arbeitskopie und warnt, wenn sie
#              uncommittete Aenderungen an versionierten Dateien hat.
#
# Ergebnis:
#   build/web/<preset>/            exportierte Dateien, dazu .br und .gz neben dem Original
#   build/web/<preset>.info        Kennung, Version, Git-Stand, Quelle, Groessen (liegt ausserhalb des
#                                  ausgelieferten Ordners; tools/deploy/deploy.sh liest sie)
#
# Umgebung: GODOT (Programm, Standard .godot-sdk/...), SOURCE_DATE_EPOCH (Datum der Kennung).
# Werkzeuge: gzip; brotli, wenn vorhanden, sonst Node (zlib, Qualitaet 11). Das Skript meldet
# Zahlen, es urteilt nicht ueber sie (Helfer liefern Beobachtungen, keine Urteile).
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
sauber=0
if [[ "${1:-}" == "--sauber" ]]; then
  sauber=1
  shift
fi
preset_klein="${1:-}"
case "$preset_klein" in
  spieler) preset="Spieler"; modus="release" ;;
  messbau) preset="Messbau"; modus="release" ;;
  testbau) preset="Testbau"; modus="debug" ;;
  *) echo "Aufruf: tools/build/web-build.sh [--sauber] <spieler|messbau|testbau>" >&2; exit 2 ;;
esac

fehler() { echo "web-build: $*" >&2; exit 1; }

# --- Preset aus export_presets.cfg lesen (Abschnitt des Presets und seine Optionen) ---------
preset_block() {
  # Gibt die Zeilen von [preset.N] und [preset.N.options] des Presets mit name="$1" aus.
  python3 - "$root/export_presets.cfg" "$1" <<'PY'
import re, sys
pfad, name = sys.argv[1], sys.argv[2]
abschnitte, aktuell = {}, None
for zeile in open(pfad, encoding="utf-8").read().splitlines():
    m = re.fullmatch(r"\[(preset\.\d+(?:\.options)?)\]", zeile)
    if m:
        aktuell = m.group(1)
        abschnitte[aktuell] = []
    elif aktuell:
        abschnitte[aktuell].append(zeile)
for k, zeilen in abschnitte.items():
    if not k.endswith(".options") and f'name="{name}"' in zeilen:
        print("\n".join(zeilen + abschnitte.get(k + ".options", [])))
        break
PY
}
block="$(preset_block "$preset")"
[[ -n "$block" ]] || fehler "Preset nicht in export_presets.cfg: $preset"

# Vorbedingung ADR-0002 (Nachtrag 2026-12-13) / ADR-0012 §1: src/*.js im include_filter.
grep -E '^include_filter=' <<<"$block" | head -1 | grep -qF 'src/*.js' \
  || fehler "Preset $preset traegt src/*.js nicht im include_filter (ADR-0012 §1, Vorbedingung)."
if ! grep -E '^exclude_filter=' <<<"$block" | head -1 | grep -qF 'build/*'; then
  echo "Hinweis: Preset $preset traegt build/* nicht im exclude_filter (ADR-0012 §1, zweite Sperre)." >&2
  echo "         Der Export laeuft trotzdem sicher, weil build_kennung.sh ./build beim Kopieren auslaesst." >&2
fi
pwa=0
grep -qx 'progressive_web_app/enabled=true' <<<"$block" && pwa=1

# --- Quelle ---------------------------------------------------------------------------------
kopf="$(git -C "$root" rev-parse HEAD)"
kennung="$("$root/tools/build/build_kennung.sh" print)"
quelle_art="arbeitskopie"
unsauber="nein"
auszug=""
aufraeumen() { [[ -n "$auszug" ]] && rm -r -- "$auszug"; return 0; }
trap aufraeumen EXIT
if [[ "$sauber" -eq 1 ]]; then
  auszug="$(mktemp -d)"
  git -C "$root" archive --format=tar HEAD | tar -C "$auszug" -xf -
  export OTD_EXPORT_QUELLE="$auszug"
  quelle_art="HEAD (git archive)"
else
  if [[ -n "$(git -C "$root" status --porcelain --untracked-files=no)" ]]; then
    unsauber="ja"
    echo "WARNUNG: Die Arbeitskopie hat uncommittete Aenderungen. Die Kennung $kennung nennt HEAD," >&2
    echo "         der Export enthaelt aber die Arbeitskopie. Fuer oeffentliche Builds --sauber nutzen." >&2
  fi
fi

# --- Version pruefen (ADR-0012 §1, einstieg/022) ---------------------------------------------
# Vor dem Leeren des Ausgabeordners: Ein abgelehnter Bau laesst den vorigen stehen.
version_optionen=()
[[ "$sauber" -eq 1 && "$preset_klein" == "spieler" ]] && version_optionen=(--oeffentlich)
version="$(python3 "$root/tools/build/version_pruefen.py" --repo "$root" --quelle "${auszug:-$root}" "${version_optionen[@]}")" \
  || fehler "Version des Spiels ungueltig oder schon ausgeliefert; Bau abgebrochen."

# --- Ausgabeordner (ADR-0012 §1 Schritt 2) --------------------------------------------------
aus="$root/build/web/$preset_klein"
info="$root/build/web/$preset_klein.info"
mkdir -p "$root/build"
[[ -f "$root/build/.gdignore" ]] || : >"$root/build/.gdignore"
if [[ -d "$aus" ]]; then
  rm -r -- "$aus"
fi
mkdir -p "$aus"
rm -f -- "$info"

# --- Export mit Kennung (Schritt 3) ----------------------------------------------------------
echo "Export $preset ($modus) aus $quelle_art, Kennung $kennung ..."
"$root/tools/build/build_kennung.sh" export "$preset" "$aus/index.html" "$modus"

for f in index.html index.js index.wasm index.pck; do
  [[ -s "$aus/$f" ]] || fehler "Exportdatei fehlt oder ist leer: $f"
done

# --- Probe auf Verunreinigung (Schritt 7, vorgezogen: vor jeder Nachbearbeitung) ------------
if grep -aqF 'build/web/' "$aus/index.pck"; then
  fehler "index.pck enthaelt den Pfadteil build/web/: ein frueherer Build steckt im Paket (ADR-0012 B6)."
fi

# --- Manifest und Icons ohne PWA-Option (ADR-0010, Rollback plan) ----------------------------
# Mit PWA-Option schreibt der Export Manifest und Icons selbst.
if [[ "$pwa" -eq 0 ]]; then
  grep -qF 'rel="manifest" href="index.manifest.json"' "$aus/index.html" || fehler "index.html bindet das Manifest nicht ein."
  cp -- "${auszug:-$root}"/web/pwa/index.manifest.json "${auszug:-$root}"/web/pwa/index.*x*.png "$aus/"
  python3 - "$aus" <<'PY' || fehler "Manifest unlesbar oder ein Icon daraus fehlt."
import json, os, sys
m = json.load(open(os.path.join(sys.argv[1], "index.manifest.json"), encoding="utf-8"))
sys.exit(not m["icons"] or any(not os.path.isfile(os.path.join(sys.argv[1], i["src"])) for i in m["icons"]))
PY
fi

# --- Vorcache-Schritt nur mit PWA (Schritt 4, ADR-0010 Entscheidung 7) ----------------------
if [[ "$pwa" -eq 1 ]]; then
  sw="$aus/index.service.worker.js"
  [[ -f "$sw" ]] || fehler "PWA-Preset, aber index.service.worker.js fehlt."
  python3 "${auszug:-$root}/tools/build/service_worker.py" "$aus" "$kennung" || fehler "Vorcache-Schritt gescheitert."
else
  # Schaltet einen Worker aus einem anderen Release ab, falls auf diesen Build zurueckgeschaltet wird (ADR-0010, Rollback plan).
  cp -- "${auszug:-$root}/web/pwa/abschalten.service.worker.js" "$aus/index.service.worker.js"
  echo "Ohne PWA-Option: Ersatz-Worker als index.service.worker.js abgelegt, kein Vorcache-Schritt (ADR-0010 Entscheidung 7 greift erst mit PWA)."
fi

# --- Vorkomprimieren (Schritt 5) ------------------------------------------------------------
if command -v brotli >/dev/null 2>&1; then
  br_werkzeug="brotli -q 11"
  br() { brotli -q 11 -k -f -o "$1.br" -- "$1"; }
elif command -v node >/dev/null 2>&1; then
  br_werkzeug="node zlib (Qualitaet 11)"
  br() {
    node -e '
      const fs = require("fs"), z = require("zlib");
      const f = process.argv[1], d = fs.readFileSync(f);
      const o = z.brotliCompressSync(d, { params: {
        [z.constants.BROTLI_PARAM_QUALITY]: 11,
        [z.constants.BROTLI_PARAM_LGWIN]: 24,
        [z.constants.BROTLI_PARAM_SIZE_HINT]: d.length } });
      fs.writeFileSync(f + ".br", o);' "$1"
  }
else
  fehler "Weder brotli noch node gefunden; Brotli-Vorkompression nicht moeglich."
fi
n=0
while IFS= read -r -d '' f; do
  gzip -9 -k -n -f -- "$f"
  br "$f"
  n=$((n + 1))
done < <(find "$aus" -maxdepth 1 -type f \( -name '*.wasm' -o -name '*.pck' -o -name '*.js' -o -name '*.html' -o -name '*.json' \) -print0)
echo "Vorkomprimiert: $n Dateien (gzip -9, Brotli ueber $br_werkzeug)."

# --- Groessen (Schritt 6) -------------------------------------------------------------------
yaml_wert() { grep -E "^\s+$1:" "$root/project.yaml" | head -1 | sed -E 's/^[^:]+:\s*([0-9.]+).*/\1/'; }
mb() { awk -v b="$1" 'BEGIN { printf "%.2f", b / 1000000 }'; }
gr() { stat -c %s -- "$1"; }
ziel_gzip="$(yaml_wert download_gzip_mb || true)"
ziel_wasm="$(yaml_wert wasm_raw_mb || true)"
w=$(gr "$aus/index.wasm"); wg=$(gr "$aus/index.wasm.gz"); wb=$(gr "$aus/index.wasm.br")
p=$(gr "$aus/index.pck"); pg=$(gr "$aus/index.pck.gz"); pb=$(gr "$aus/index.pck.br")
summe_g=$((wg + pg)); summe_b=$((wb + pb))
gesamt=$(du -sb "$aus" | cut -f1)
{
  echo "kennung=$kennung"
  echo "version=$version"
  echo "git_head=$kopf"
  echo "preset=$preset"
  echo "modus=$modus"
  echo "quelle=$quelle_art"
  echo "arbeitskopie_unsauber=$unsauber"
  echo "pwa=$pwa"
  echo "brotli=$br_werkzeug"
  echo "index_wasm_roh=$w"
  echo "index_wasm_gzip=$wg"
  echo "index_wasm_br=$wb"
  echo "index_pck_roh=$p"
  echo "index_pck_gzip=$pg"
  echo "index_pck_br=$pb"
  echo "ordner_byte=$gesamt"
  echo "erstellt_utc=$(date -u +%Y-%m-%dT%H:%M:%SZ)"
} >"$info"

printf '\n%-12s %12s %12s %12s\n' "Datei" "roh MB" "gzip MB" "brotli MB"
printf '%-12s %12s %12s %12s\n' "index.wasm" "$(mb "$w")" "$(mb "$wg")" "$(mb "$wb")"
printf '%-12s %12s %12s %12s\n' "index.pck" "$(mb "$p")" "$(mb "$pg")" "$(mb "$pb")"
printf '%-12s %12s %12s %12s\n' "wasm+pck" "$(mb $((w + p)))" "$(mb "$summe_g")" "$(mb "$summe_b")"
echo "Vergleichswerte project.yaml: download_gzip_mb=${ziel_gzip:-?}, wasm_raw_mb=${ziel_wasm:-?} (nur gemeldet, kein Urteil)."
echo "Ordner $aus: $(mb "$gesamt") MB, Info: $info"
