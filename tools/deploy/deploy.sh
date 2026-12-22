#!/usr/bin/env bash
# ENTWURF: Auslieferung des Godot-Web-Builds auf den eigenen Server (Release-Ordner + Symlink).
#
# Aufbau auf dem Server (einmalig eingerichtet, siehe README.md "Ersteinrichtung"):
#   <web-wurzel>/releases/<release-id>/   ausgelieferte Dateien eines Builds
#   <web-wurzel>/manifests/<release-id>.sha256
#   <web-wurzel>/staging/                 Zwischenablage beim Hochladen
#   <web-wurzel>/current -> releases/<release-id>   (nginx-root)
#   <web-wurzel>/previous                 Release-ID vor dem letzten Umschalten (fuer zurueck)
# Die Ablage gehoert dem Deploy-Benutzer. Ein gewoehnlicher Deploy braucht weder root noch ein
# Neuladen von nginx.
#
# Aufruf:
#   tools/deploy/deploy.sh [--trocken] pruefen      [<build-ordner>]   lokale Pruefung, kein Netz
#   tools/deploy/deploy.sh [--trocken] hochladen    [<build-ordner>]   hochladen, Pruefsummen, ablegen
#   tools/deploy/deploy.sh [--trocken] aktivieren   <release-id>       current umsetzen
#   tools/deploy/deploy.sh [--trocken] zurueck                         auf previous zurueckschalten
#   tools/deploy/deploy.sh             liste                           Releases und current zeigen
#   tools/deploy/deploy.sh [--trocken] aufraeumen   [<anzahl>]         alte Releases loeschen (Std. 5 behalten)
#   tools/deploy/deploy.sh             online                          oeffentliche Header pruefen
#
#   --trocken   zeigt die Befehle fuer den Server, statt sie auszufuehren.
#   <build-ordner> Standard build/web/spieler (von tools/build/web-build.sh --sauber spieler).
#
# Konfiguration: tools/deploy/deploy.local.env (gitignoriert; Vorlage deploy.local.env.beispiel).
# Server, Benutzer und Schluessel stehen nur dort, nie im Repository.
set -euo pipefail

hier="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
root="$(cd "$hier/../.." && pwd)"
trocken=0
if [[ "${1:-}" == "--trocken" ]]; then
  trocken=1
  shift
fi
befehl="${1:-}"
shift || true

fehler() { echo "deploy: $*" >&2; exit 1; }

konfig="${OTD_DEPLOY_KONFIG:-$hier/deploy.local.env}"
laden() {
  [[ -f "$konfig" ]] || fehler "Konfiguration fehlt: $konfig (Vorlage: $hier/deploy.local.env.beispiel)"
  # shellcheck disable=SC1090
  source "$konfig"
  : "${OTD_SSH_ZIEL:?OTD_SSH_ZIEL fehlt (benutzer@server)}"
  : "${OTD_SSH_SCHLUESSEL:?OTD_SSH_SCHLUESSEL fehlt}"
  : "${OTD_KNOWN_HOSTS:?OTD_KNOWN_HOSTS fehlt}"
  : "${OTD_WEB_WURZEL:?OTD_WEB_WURZEL fehlt}"
  : "${OTD_URL:?OTD_URL fehlt (https://...)}"
  if [[ "$OTD_SSH_ZIEL" == "lokal" ]]; then
    # Probebetrieb ohne Server: die Fernskripte laufen lokal (OTD_WEB_WURZEL ist ein lokaler Ordner).
    ssh_cmd=(bash -c)
    return 0
  fi
  ssh_cmd=(ssh -F /dev/null -T -o BatchMode=yes -o ConnectTimeout=10 -o StrictHostKeyChecking=yes
    -o "UserKnownHostsFile=$OTD_KNOWN_HOSTS" -o IdentitiesOnly=yes -i "$OTD_SSH_SCHLUESSEL" "$OTD_SSH_ZIEL")
}

# Fuehrt ein Bash-Skript auf dem Server aus: fern <skript> [argumente...]. Das Skript geht als
# Argument an "bash -c", damit stdin fuer Daten (das tar-Archiv beim Hochladen) frei bleibt.
# Im Trockenlauf nur Ausgabe.
fern() {
  local skript="$1" befehlszeile
  shift
  if [[ "$trocken" -eq 1 ]]; then
    echo "--- [trocken] auf dem Server, Argumente: $*"
    printf '%s\n' "$skript"
    return 0
  fi
  befehlszeile="bash -c $(printf '%q' "$skript") otd-deploy"
  [[ $# -gt 0 ]] && befehlszeile+=" $(printf '%q ' "$@")"
  "${ssh_cmd[@]}" "$befehlszeile"
}

# Liest ein Fernskript aus einem Heredoc in eine Variable: skript NAME <<'FERN' ... FERN
skript() { IFS= read -r -d '' "$1" || true; }

# Dateien, die der Build vorkomprimiert (ADR-0012 §1 Schritt 5).
komprimierbar() { find "$1" -maxdepth 1 -type f \( -name '*.wasm' -o -name '*.pck' -o -name '*.js' -o -name '*.html' -o -name '*.json' \) -print0; }

# Vergleicht den Ordner mit summen.txt daneben (sha256sum-Format), falls vorhanden:
# jede Datei gleich, keine fehlt, keine ist zu viel. So geht genau der vorgegebene Bau hoch.
summen_pruefen() {
  local d="$1" liste name auszug n basis
  liste="$(dirname "$d")/summen.txt"
  name="$(basename "$d")"
  if [[ ! -f "$liste" ]]; then
    echo "Hinweis: keine summen.txt neben dem Build; der Inhalt ist nicht gegen eine Vorgabe geprueft." >&2
    return 0
  fi
  auszug="$(awk -v p="$name/" '{ f = $0; sub(/^[0-9a-f]+ [ *]/, "", f); sub(/^\.\//, "", f); if (index(f, p) == 1) print }' "$liste")"
  basis="$(dirname "$d")"
  # Die Pfade gelten ab dem Elternordner (spieler/index.pck) oder ab dem Build-Ordner selbst (./index.pck).
  if [[ -z "$auszug" ]]; then
    auszug="$(cat "$liste")"
    basis="$d"
  fi
  [[ -n "$auszug" ]] || fehler "summen.txt ist leer: $liste"
  (cd "$basis" && sha256sum --quiet --strict -c - <<<"$auszug") || fehler "Build weicht von summen.txt ab: $liste"
  n="$(find "$d" -type f | wc -l)"
  [[ "$(wc -l <<<"$auszug")" -eq "$n" ]] || fehler "Dateizahl weicht von summen.txt ab (Ordner $n): $liste"
  echo "summen.txt stimmt: $n Dateien, index.pck $(sha256sum "$d/index.pck" | cut -c1-12)"
}

lokal_pruefen() {
  local d="$1" info="$1.info" f fehlt=0
  [[ -d "$d" ]] || fehler "Build-Ordner fehlt: $d"
  [[ -f "$info" ]] || fehler "Build-Info fehlt: $info (Build mit tools/build/web-build.sh erzeugen)"
  for f in index.html index.js index.wasm index.pck; do
    [[ -s "$d/$f" ]] || fehler "Datei fehlt im Build: $f"
  done
  while IFS= read -r -d '' f; do
    [[ -s "$f.br" && -s "$f.gz" ]] || { echo "ohne .br/.gz: ${f#$d/}" >&2; fehlt=1; }
  done < <(komprimierbar "$d")
  [[ "$fehlt" -eq 0 ]] || fehler "Vorkomprimierte Fassungen fehlen (nginx wuerde sonst roh oder falsch ausliefern)."
  if grep -aqF 'build/web/' "$d/index.pck"; then
    fehler "index.pck enthaelt build/web/ (frueherer Build im Paket, ADR-0012 B6)."
  fi
  if grep -qx 'arbeitskopie_unsauber=ja' "$info" && [[ "${OTD_ERLAUBE_UNSAUBER:-0}" != "1" ]]; then
    fehler "Build stammt aus einer unsauberen Arbeitskopie. Neu bauen mit --sauber (oder OTD_ERLAUBE_UNSAUBER=1)."
  fi
  if ! grep -qx 'quelle=HEAD (git archive)' "$info"; then
    echo "Hinweis: Build nicht mit --sauber erzeugt; Kennung und Inhalt koennen abweichen." >&2
  fi
  summen_pruefen "$d"
  echo "Lokal geprueft: $d ($(grep '^kennung=' "$info" | cut -d= -f2), $(du -sh "$d" | cut -f1))"
}

release_id() {
  local info="$1.info" k
  k="$(grep '^kennung=' "$info" | cut -d= -f2)"
  [[ "$k" =~ ^[0-9a-f]{7}-[0-9]{8}$ ]] || fehler "Unerwartete Build-Kennung in $info: $k"
  printf '%s-%s\n' "$k" "$(date -u +%H%M%S)"
}

hochladen() {
  local d="${1:-$root/build/web/spieler}" id manifest
  d="$(cd "$d" && pwd)"
  lokal_pruefen "$d"
  laden
  id="$(release_id "$d")"
  manifest="$(mktemp)"
  (cd "$d" && find . -type f -print0 | sort -z | xargs -0 sha256sum) >"$manifest"
  echo "Release $id: $(wc -l <"$manifest") Dateien"
  # Schritt 1: Staging anlegen und Manifest ablegen (kleiner Strom).
  skript _s <<'FERN'
set -euo pipefail
wurzel="$1"; id="$2"
case "$id" in (*/*|.*|"") echo "ungueltige Release-ID: $id" >&2; exit 2;; esac
cd "$wurzel"
[[ -e "releases/$id" || -e "staging/$id" ]] && { echo "Release existiert schon: $id" >&2; exit 1; }
umask 022
mkdir "staging/$id"
cat >"manifests/$id.sha256.neu"
FERN
  if [[ "$trocken" -eq 1 ]]; then fern "$_s" "$OTD_WEB_WURZEL" "$id"; else fern "$_s" "$OTD_WEB_WURZEL" "$id" <"$manifest"; fi
  # Schritt 2: Dateien als tar-Strom, Pruefsummen auf dem Server, dann atomar nach releases/.
  skript _s <<'FERN'
set -euo pipefail
wurzel="$1"; id="$2"
case "$id" in (*/*|.*|"") echo "ungueltige Release-ID: $id" >&2; exit 2;; esac
cd "$wurzel"
umask 022
st="staging/$id"
tar -C "$st" --no-same-owner --no-same-permissions -xf -
(cd "$st" && sha256sum --quiet --strict -c "../../manifests/$id.sha256.neu")
n_manifest="$(wc -l <"manifests/$id.sha256.neu")"
n_dateien="$(find "$st" -type f | wc -l)"
[[ "$n_manifest" -eq "$n_dateien" ]] || { echo "Dateizahl weicht ab: Manifest $n_manifest, Ablage $n_dateien" >&2; exit 1; }
mv "manifests/$id.sha256.neu" "manifests/$id.sha256"
mv -T "$st" "releases/$id"
echo "Abgelegt: releases/$id ($n_dateien Dateien, $(du -sh "releases/$id" | cut -f1)), Pruefsummen gleich."
FERN
  if [[ "$trocken" -eq 1 ]]; then
    echo "--- [trocken] Datenstrom: tar -C $d -cf - . | ssh ..."
    fern "$_s" "$OTD_WEB_WURZEL" "$id"
  else
    tar -C "$d" -cf - . | fern "$_s" "$OTD_WEB_WURZEL" "$id"
  fi
  rm -f -- "$manifest"
  echo "Naechster Schritt: tools/deploy/deploy.sh aktivieren $id"
}

aktivieren() {
  local id="${1:-}"
  [[ -n "$id" ]] || fehler "Aufruf: deploy.sh aktivieren <release-id>"
  laden
  skript _s <<'FERN'
set -euo pipefail
wurzel="$1"; id="$2"
case "$id" in (*/*|.*|"") echo "ungueltige Release-ID: $id" >&2; exit 2;; esac
cd "$wurzel"
[[ -d "releases/$id" ]] || { echo "Release fehlt: $id" >&2; exit 1; }
[[ -f "manifests/$id.sha256" ]] || { echo "Manifest fehlt: $id" >&2; exit 1; }
(cd "releases/$id" && sha256sum --quiet -c "../../manifests/$id.sha256")
alt=""
[[ -L current ]] && alt="$(basename "$(readlink current)")"
[[ "$alt" == "$id" ]] && { echo "Schon aktiv: $id"; exit 0; }
ln -sfn "releases/$id" current.neu
mv -T current.neu current
[[ -n "$alt" ]] && printf '%s\n' "$alt" >previous
echo "Aktiv: $id (vorher: ${alt:-keins})"
FERN
  fern "$_s"  "$OTD_WEB_WURZEL" "$id"
}

zurueck() {
  laden
  skript _s <<'FERN'
set -euo pipefail
cd "$1"
[[ -s previous ]] || { echo "Kein vorheriges Release vermerkt." >&2; exit 1; }
ziel="$(cat previous)"
[[ -d "releases/$ziel" ]] || { echo "Vorheriges Release fehlt: $ziel" >&2; exit 1; }
alt="$(basename "$(readlink current)")"
ln -sfn "releases/$ziel" current.neu
mv -T current.neu current
printf '%s\n' "$alt" >previous
echo "Zurueckgeschaltet: $ziel (vorher: $alt)"
FERN
  fern "$_s"  "$OTD_WEB_WURZEL"
}

liste() {
  laden
  trocken=0
  skript _s <<'FERN'
set -euo pipefail
cd "$1"
echo "current:  $(readlink current 2>/dev/null || echo -)"
echo "previous: $(cat previous 2>/dev/null || echo -)"
ls -1t releases | while read -r r; do echo "  $r  $(du -sh "releases/$r" | cut -f1)"; done
df -h . | tail -1
FERN
  fern "$_s"  "$OTD_WEB_WURZEL"
}

aufraeumen() {
  local behalten="${1:-5}"
  [[ "$behalten" =~ ^[0-9]+$ && "$behalten" -ge 2 ]] || fehler "Anzahl muss eine Zahl >= 2 sein."
  laden
  skript _s <<'FERN'
set -euo pipefail
cd "$1"; behalten="$2"
aktiv="$(basename "$(readlink current 2>/dev/null || echo -)")"
vorher="$(cat previous 2>/dev/null || echo -)"
ls -1t releases | tail -n "+$((behalten + 1))" | while read -r r; do
  [[ "$r" == "$aktiv" || "$r" == "$vorher" ]] && continue
  rm -r -- "releases/$r"
  rm -f -- "manifests/$r.sha256"
  echo "geloescht: $r"
done
FERN
  fern "$_s"  "$OTD_WEB_WURZEL" "$behalten"
}

online() {
  laden
  local u="${OTD_URL%/}" h ok=1
  kopf() { curl -sS -o /dev/null -D - "$@"; }
  pruefe() { # <Beschreibung> <Muster> <Header-Text>
    if grep -qiE "$2" <<<"$3"; then echo "  ok    $1"; else echo "  FEHLT $1"; ok=0; fi
  }
  echo "/ :"
  h="$(kopf "$u/")"
  pruefe "302 auf /index.html" '^location: (https://[^/]+)?/index\.html' "$h"
  echo "index.html :"
  h="$(kopf -H 'Accept-Encoding: br, gzip' "$u/index.html")"
  pruefe "200" '^HTTP/[0-9.]+ 200' "$h"
  pruefe "Cache-Control no-cache" '^cache-control: no-cache' "$h"
  pruefe "Content-Encoding br" '^content-encoding: br' "$h"
  pruefe "keine COOP/COEP" '^HTTP' "$h"
  if grep -qiE '^cross-origin-(opener|embedder)-policy:' <<<"$h"; then echo "  FEHLER COOP/COEP gesetzt"; ok=0; fi
  echo "index.wasm (br) :"
  h="$(kopf -H 'Accept-Encoding: br, gzip' "$u/index.wasm")"
  pruefe "200" '^HTTP/[0-9.]+ 200' "$h"
  pruefe "Content-Type application/wasm" '^content-type: application/wasm' "$h"
  pruefe "Content-Encoding br" '^content-encoding: br' "$h"
  pruefe "Vary Accept-Encoding" '^vary: .*accept-encoding' "$h"
  # Ein Proxy wie Cloudflare entfernt starke ETags, wenn er neu komprimiert; dann fehlt die
  # 304-Antwort ohne Download (ADR-0012 §2). Gemeldet, nicht verlangt.
  grep -qiE '^etag: ' <<<"$h" && echo "  ok    ETag" || echo "  HINWEIS kein ETag (Proxy davor?)"
  echo "index.wasm (nur gzip) :"
  h="$(kopf -H 'Accept-Encoding: gzip' "$u/index.wasm")"
  pruefe "Content-Encoding gzip" '^content-encoding: gzip' "$h"
  echo "index.pck (br) :"
  h="$(kopf -H 'Accept-Encoding: br' "$u/index.pck")"
  pruefe "200" '^HTTP/[0-9.]+ 200' "$h"
  pruefe "Content-Encoding br" '^content-encoding: br' "$h"
  echo "index.wasm.br direkt :"
  h="$(kopf "$u/index.wasm.br")"
  pruefe "404" '^HTTP/[0-9.]+ 404' "$h"
  [[ "$ok" -eq 1 ]] && echo "Alle Header wie erwartet." || { echo "Abweichungen, siehe oben." >&2; return 1; }
}

case "$befehl" in
  pruefen) d="${1:-$root/build/web/spieler}"; lokal_pruefen "$(cd "$d" && pwd)" ;;
  hochladen) hochladen "$@" ;;
  aktivieren) aktivieren "$@" ;;
  zurueck) zurueck ;;
  liste) liste ;;
  aufraeumen) aufraeumen "$@" ;;
  online) online ;;
  *) sed -n '2,25p' "$0" | sed 's/^# \{0,1\}//'; exit 2 ;;
esac
