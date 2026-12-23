#!/usr/bin/env python3
"""Bearbeitet den exportierten Service Worker nach (ADR-0010 Entscheidung 7, ADR-0012 §1 Schritt 4).

Aufruf: service_worker.py <Ausgabeordner> <Build-Kennung>

Drei Stellen in index.service.worker.js, jede muss genau einmal vorkommen, sonst Abbruch ohne Änderung:
  1. index.wasm, index.pck und alle CACHEABLE_FILES kommen in CACHED_FILES.
  2. install lädt jede Datei mit ihrer SHA-256-Summe, die HTML-Seiten nur mit der Build-Kennung: Der Proxy vor der
     öffentlichen Adresse ändert HTML bei jedem Abruf. Passt eine Datei nicht zum Build, bleibt der alte Worker aktiv.
  3. Fehlt beim Start eine Datei im Cache, verwirft der Worker den ganzen Cache, statt alte und neue Dateien zu mischen.
Dafür trägt jede HTML-Seite aus CACHED_FILES die Kennung als `<meta name="otd-build">`.
Bricht auch ab, wenn der Ersatz-Worker ein anderes Cache-Präfix nennt als der Export.
Läuft nach allen anderen Änderungen an den Exportdateien und vor dem Vorkomprimieren.
"""
import base64
import hashlib
import json
import os
import re
import sys

OPTIONAL = re.compile(r"const CACHEABLE_FILES = (\[[^\]]*\]);")
PRAEFIX = re.compile(r"^const CACHE_PREFIX = '([^']*)';", re.M)
ERSATZ = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "web", "pwa", "abschalten.service.worker.js")
LISTE = re.compile(r"const CACHED_FILES = (\[[^\]]*\]);")
LADEN = "cache.addAll(CACHED_FILES)"
KENNUNG = re.compile(r"[0-9A-Za-z.-]{1,32}")
KOPF = '<meta charset="utf-8">'
# Die Seiten kommen zuerst: Passt eine nicht, bleibt kein halb gefüllter Cache liegen. addAll legt alles oder nichts ab.
INSTALLIEREN = """
// OTD: Lädt genau die Dateien dieses Builds. Jede Abweichung lässt die Installation scheitern.
async function otdInstallieren(cache) {
	const seiten = await Promise.all(SEITEN.map(async (f) => {
		const antwort = await fetch(f, { cache: 'no-cache' });
		if (!antwort.ok || antwort.redirected || !(await antwort.clone().text()).includes(SEITEN_MARKE)) {
			throw new Error(`Seite gehört nicht zu diesem Build: ${f}`);
		}
		return antwort;
	}));
	await cache.addAll(Object.keys(SUMMEN).map((f) => new Request(f, { cache: 'no-cache', integrity: SUMMEN[f] })));
	await Promise.all(SEITEN.map((f, i) => cache.put(f, seiten[i])));
}"""
LUECKE = "const response = await fetchAndCache(event, cache, isCacheable);\n\t\t\t\t\t\t\treturn response;"
LUECKE_NEU = (
    "// OTD: Lücke im Cache. Alles vom Server laden und den Cache verwerfen, nie mischen.\n\t\t\t\t\t\t\t"
    "const response = await fetchAndCache(event, cache, false);\n\t\t\t\t\t\t\t"
    "await caches.delete(CACHE_NAME);\n\t\t\t\t\t\t\treturn response;"
)


def summe(pfad: str) -> str:
    with open(pfad, "rb") as datei:
        return "sha256-" + base64.b64encode(hashlib.sha256(datei.read()).digest()).decode("ascii")


def bearbeiten(ordner: str, kennung: str) -> tuple[list[str], list[str]]:
    if not KENNUNG.fullmatch(kennung):
        raise SystemExit(f"service_worker: Build-Kennung unbrauchbar: {kennung!r}")
    pfad = os.path.join(ordner, "index.service.worker.js")
    with open(pfad, encoding="utf-8") as datei:
        text = datei.read()
    listen = LISTE.findall(text)
    optional = OPTIONAL.findall(text)
    for name, anzahl in (("CACHED_FILES", len(listen)), ("CACHEABLE_FILES", len(optional)), (LADEN, text.count(LADEN)), ("Zweig für fehlende Dateien", text.count(LUECKE))):
        if anzahl != 1:
            raise SystemExit(f"service_worker: Stelle nicht genau einmal gefunden ({anzahl}): {name}")
    with open(ERSATZ, encoding="utf-8") as datei:
        ersatz = PRAEFIX.findall(datei.read())
    if len(ersatz) != 1 or PRAEFIX.findall(text) != ersatz:
        raise SystemExit("service_worker: CACHE_PREFIX weicht von web/pwa/abschalten.service.worker.js ab; der Ersatz-Worker ließe Caches liegen.")
    dateien = json.loads(listen[0])
    # Auch jede weitere nachgeladene Datei: Fehlte sie nach install, gälte der Cache bei jedem Start als lückenhaft.
    # Jede Datei nur einmal: addAll lehnt doppelte Einträge ab, und der Worker würde nie aktiv.
    dateien = list(dict.fromkeys([*dateien, "index.wasm", "index.pck", *json.loads(optional[0])]))
    fehlend = [d for d in dateien if not os.path.isfile(os.path.join(ordner, d))]
    if fehlend:
        raise SystemExit("service_worker: Datei aus CACHED_FILES fehlt im Build: " + ", ".join(fehlend))
    seiten = [d for d in dateien if d.endswith(".html")]
    marke = f'<meta name="otd-build" content="{kennung}">'
    inhalte = {}
    for seite in seiten:
        with open(os.path.join(ordner, seite), encoding="utf-8") as datei:
            inhalte[seite] = datei.read()
        if inhalte[seite].count(KOPF) != 1 or "otd-build" in inhalte[seite]:
            raise SystemExit(f"service_worker: Stelle für die Build-Kennung nicht genau einmal gefunden: {seite}")
    for seite, inhalt in inhalte.items():
        with open(os.path.join(ordner, seite), "w", encoding="utf-8") as datei:
            datei.write(inhalt.replace(KOPF, KOPF + marke))
    summen = {d: summe(os.path.join(ordner, d)) for d in dateien if d not in seiten}
    text = LISTE.sub(
        lambda _: f"const CACHED_FILES = {json.dumps(dateien)};\n"
        f"// OTD: Prüfsumme je Datei dieses Builds.\nconst SUMMEN = {json.dumps(summen)};\n"
        f"// OTD: HTML-Seiten und die Build-Kennung, die in ihnen stehen muss.\nconst SEITEN = {json.dumps(seiten)};\n"
        f"const SEITEN_MARKE = {json.dumps(marke)};" + INSTALLIEREN, text)
    text = text.replace(LADEN, "otdInstallieren(cache)")
    text = text.replace(LUECKE, LUECKE_NEU)
    with open(pfad, "w", encoding="utf-8") as datei:
        datei.write(text)
    return list(summen), seiten


if __name__ == "__main__":
    if len(sys.argv) != 3:
        raise SystemExit("Aufruf: service_worker.py <Ausgabeordner> <Build-Kennung>")
    geprueft, markiert = bearbeiten(sys.argv[1], sys.argv[2])
    print(f"Service Worker: {', '.join(geprueft)} mit Prüfsumme, {', '.join(markiert)} mit Kennung {sys.argv[2]}.")
