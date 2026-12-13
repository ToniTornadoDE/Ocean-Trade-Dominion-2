# Evidence: Build-Kennung im Export (Host-Story 003, TR-messung-009)

Datum: 2026-12-12 | Engine: Godot 4.7.2.stable

**Eingabe für die ADR Build und Auslieferung.** Keine ADR regelt bisher, wie der Export die Kennung setzt; dies ist der gewählte Weg.

## Gewählter Weg

- **Träger:** Projekteinstellung `linienwerk/build_kennung` (Abschnitt `[linienwerk]`, Schlüssel `build_kennung` in `project.godot` der Exportkopie). Lesbar im exportierten Build mit `ProjectSettings.get_setting("linienwerk/build_kennung", "")` (Story 005 liest sie).
- **Quelle:** `<Git-Kurzhash 7 Zeichen>-<UTC-Datum JJJJMMTT>`, z. B. `d7a29e2-20261212` (16 Byte, Grenze 32). Datum aus `SOURCE_DATE_EPOCH`, sonst Jetzt.
- **Werkzeug:** `tools/build/build_kennung.sh` (`print`, `key`, `export <Preset> <Zieldatei>`). `export` kopiert das Projekt in ein temporäres Verzeichnis, hängt die Einstellung an `project.godot` der Kopie und exportiert headless von dort. `project.godot` im Repo bleibt unverändert.
- **Fehlt die Kennung** (Editor-Lauf, Export ohne Werkzeug): `get_setting` gibt den Vorgabewert zurück. Der Rückgabewert dafür ist Sache von Story 005.

## Verworfene Wege (geprüft)

| Weg | Ergebnis |
|---|---|
| `override.cfg` im Projektordner vor dem Export | Wert steht **nicht** im Paket (Lesung im Export: `FEHLT`). Verworfen. |
| Tracked `project.godot` vor dem Export ändern und zurücksetzen | Nicht gewählt: verändert eine versionierte Datei, bei Abbruch bleibt der Rest. |
| `custom_features` in `export_presets.cfg` | Nicht gewählt: Feature-Tags sind Namen, kein Wert; Laufzeit müsste den Wert raten. |

## Beobachtung

Für jedes Preset lief `bash tools/build/build_kennung.sh export <Preset> <Scratchpad>/s003/ex/<Preset>/index.html`; danach las `godot --headless --main-pack index.pck -s <Lese-Skript>` die Einstellung aus dem Paket:

| Preset | Wert im Paket | Byte |
|---|---|---|
| Spieler | `d7a29e2-20261212` | 16 |
| Messbau | `d7a29e2-20261212` | 16 |
| Testbau | `d7a29e2-20261212` | 16 |

Hinweis: Godot 4.7.2 beendet sich nach dem fertigen Export mit Exit 132 (Absturz beim Beenden, bekannt aus Story 002). Das Werkzeug prüft in diesem Fall `savepack ... DONE` und ein neues `.pck` und meldet es auf stderr.

## Offene Punkte

- `.gitignore` nimmt `tools/build/` und `export_presets.cfg` per Ausnahme (`!/tools/build/`, `!/export_presets.cfg`) aus; beide sind versioniert (geprüft 2026-12-13 mit `git ls-files`).
- Ein unsauberer Arbeitsbaum ändert die Kennung nicht (kein `-dirty`).
- Die Kennung ist Git-abhängig: ohne `.git` bricht `export` ab.
