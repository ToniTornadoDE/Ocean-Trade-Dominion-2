# Bauwerkzeug der Weltdaten

Headless GDScript (ADR-0004 Abschnitt 7, Weltdaten Story 022). Läuft nie auf dem Gerät; `tools/`
ist vom Export ausgeschlossen.

## Aufruf

    .godot-sdk/Godot_v4.7.2-stable_linux.x86_64 --headless --path . \
        --script res://tools/weltdaten/bauen.gd -- [Optionen]

Exit-Code 0 bei Erfolg, 1 bei jedem Verstoß. Bei einem Verstoß schreibt der Lauf keine Datei
(erst alles prüfen, dann schreiben). Die CI ruft das Werkzeug vor dem Export auf
(Anbindung: devops-engineer).

## Optionen

| Option | Bedeutung | Standard |
|---|---|---|
| `--quelle=<Ordner>` | Ordner der Quelldaten | `res://assets/data/regeldaten/quelle` |
| `--ziel=<Ordner>` | Ordner der drei Ausgabedateien | `res://assets/data/regeldaten` |
| `--darstellung=<Ordner>` | Ordner der Darstellungsdatei `kuesten.json` | Ordner `darstellung` neben dem Zielordner (`res://assets/data/darstellung`) |
| `--konstanten=<Datei>` | Werkzeug-Konstanten | `res://tools/weltdaten/werkzeug.json` |
| `--nur-pruefen` | alles prüfen, nichts schreiben | aus |

Eine unbekannte Option ist ein Verstoß. Die Pfade dürfen `res://`, `user://` oder absolut sein.

## Quelldaten (im Quellordner, Zahlen als Texte, ADR-0004 Abschnitt 2)

- `regeldaten_quelle.json`: `{"regeldaten_version": "1", "welt": {...}, "<weiteres System>": {...}}`.
  Jeder Abschnitt außer der Version wird mit Abdruck in den Mantel von `regeldaten.json` gebaut.
- `weltkarte.json`: Format wie `Darstellung` (ADR-0004, Nachtrag Story 012): Hafenlagen und je Paar
  ein oder zwei Bögen.
- `kuesten.json`: `{"umrisse": [{"name": "<Landmasse>", "stuecke": [{"a": P, "k": P, "b": P}]}]}`
  mit `P = {"x": "<Ganzzahl>", "y": "<Ganzzahl>"}`; jedes Stück ist ein Bézier-Bogen, das Ende
  eines Stücks ist der Anfang des nächsten. Eine leere Liste ist erlaubt.

## Ausgabe

`regeldaten.json` (Mantel mit Abdrücken), `abdruecke.json`, `kennungen.json` (Formate: ADR-0004
Abschnitt 1) im Zielordner, dazu `kuesten.json` im Darstellungsordner (Nachtrag 2026-12-22 zu ADR-0004
Abschnitt 1): die geprüften Umrisse, Text der Quelldatei unverändert, ohne Version und Abdruck. Die Karte
liest sie über `Darstellung.kuesten()`. Alle vier Dateien entstehen im selben atomaren Lauf; bei einem
Verstoß oder mit `--nur-pruefen` entsteht keine. Die Standardausgabe nennt Verstöße (`VERSTOSS:`), Warnungen (`WARNUNG:`),
`dreiecke_geprueft` und jede nicht gelaufene Prüfstufe (`NICHT GELAUFEN:`).

## Prüfreihenfolge

Quelldaten lesen, Umrisse annehmen (`Umriss.umriss_pruefen`), Namensschlüssel (nur Muster),
Wertebereich der Distanz (30 bis 1000 sm), Toleranzband, Dreiecksregel, Hafenabstand, Referenzraum,
Bogenzahl, Knick, Überlauf (Warnung), Land-Kollision (nur bei angenommenen Umrissen), Version,
Abdrücke, Kennungen. Eine Version unter der höchsten gebauten ist ein Verstoß.

Die Stufen 1 bis 5 (Lader und Klasse-B-Dateien) laufen nicht; sie gehören den Epics der besitzenden
Systeme. Ein Erweiterungspunkt ist der Abschnitt-Mix in `regeldaten_quelle.json`.
