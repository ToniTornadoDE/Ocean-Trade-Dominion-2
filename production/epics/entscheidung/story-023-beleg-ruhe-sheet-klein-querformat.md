# Story 023: Beleg Ruhe, Brennpunkt-Sheet, kleines Gerät und Querformat

> **Epic**: Entscheidungs-Oberfläche
> **Status**: In Review
> **Layer**: Presentation
> **Type**: UI
> **Estimate**: M
> **Manifest Version**: 2026-12-21
> **Last Updated**: 2026-12-22 (Einhängen Teil A–F)

## Context

**GDD**: `design/gdd/entscheidungs-oberflaeche.md` (Abschnitt UI und Visual; Regel 4; Edge Case kleine Bilder; AC-35, AC-36, AC-39, AC-44)
**Requirement**: `TR-oberflaeche-007`, `TR-oberflaeche-011`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Retained Screenshots im Web-Build auf dem iPhone 18 Pro: Ruhe mit Leiste, Brennpunkt-Sheet mit eingezeichneter `daumen_oben`-Linie, kleines Gerät und Querformat. Dazu der zweizeilige Primärknopf auf 320 × 568.

**ADR Governing Implementation**: ADR-0007: Darstellung; ADR-0009: Web-Plattform-Bündel (§4, §12)
**ADR Decision Summary**: Safe Area vom Host; Querformat-Hinweis über allem.
**ADR Version**: ADR-0007 2026-12-11; ADR-0009 2026-12-14

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Belege im Web-Build (Compatibility-Renderer), nicht im Editor.

**Control Manifest Rules (this layer)**:
- Required: Belege mit `playwright@claude-plugins-official`.
- Forbidden: Zinnober außer als zitierte Marke.
- Guardrail: kein Bedienelement über `daumen_oben`.

---

## Acceptance Criteria

- [ ] **AC-35** `eo-ruhe.png` **GIVEN** Ruhe mit 3 offenen Brennpunkten, **WHEN** aufgenommen, **THEN** zeigt die Leiste drei Pillen gleicher Breite, keine Pille überlappt die Safe Area, und kein Kartenelement liegt in der Leiste.
- [ ] **AC-36** `eo-brennpunkt.png` **GIVEN** das Sheet von `BM_R` mit Prognose, **WHEN** aufgenommen, **THEN** liegen alle Bedienelemente einschließlich „Hafen ansehen“ unter `daumen_oben` (506 dp, Linie im Beleg eingezeichnet), die Prognose steht als Wort ohne Zahl, und Zinnober erscheint nur als zitierte Marke.
- [ ] **AC-39** `eo-querformat.png` und `eo-klein.png` **GIVEN** Querformat beziehungsweise `EO_KLEIN` mit offenem Brennpunkt-Sheet, **WHEN** aufgenommen, **THEN** zeigt das erste nur den Hinweis, das zweite alle 3 Felder, „Hafen ansehen“ und die Knopfzeile ohne Überlappung.
- [ ] **AC-44** **GIVEN** `EO_KLEIN` und das Sheet von `BM_R`, **WHEN** es gezeichnet wird, **THEN** steht „Maßnahme bestätigen“ zweizeilig im 48-dp-Knopf in derselben Schriftgröße wie bei `EO_REF` (K9).

---

## Implementation Notes

- Nachzug aus Story 002/003 (2026-12-21): `OberflaecheMasse` ist noch nicht in `oberflaeche.tscn` verdrahtet (Leistenhöhe, `pillen_breiten`, Sheet-Lage), und der Host liest `assets/data/darstellung/oberflaeche.json` noch nicht (Muster `LadebildschirmWerte.aus_text`). Vor den Belegen hier verdrahten; Host-Änderung mit der Host-/Zeitraffer-Session abstimmen.
- Nachzug aus Story 029/030 (2026-12-21, Entscheidung des Koordinators): Ergebniskarte in einer Szene verdrahten (über das Kerbe-Sheet aus Story 028 oder eine Belegszene im Web-Build) und die Playwright-Belege `nw-ergebniskarten.png`, `nw-zusaetze.png`, `nw-karte-0ms.png`, `nw-karte-1000ms.png` aus dem Web-Build nachholen; der Host lädt dafür `assets/data/darstellung/ergebniskarte.json`.
- Nachzug Texte (2026-12-21): Keine Story verdrahtet bisher die Nachweis-Texte der Ergebniskarte. In `assets/data/darstellung/nachweis_texte.json` die Schlüssel für die fünf Vergleichswörter („wie prognostiziert“, „stärker als prognostiziert“, „schwächer als prognostiziert“, „anders als prognostiziert“, „ohne Prognose“) und „nicht ermittelt“ nachtragen (Nachweis-GDD, UI Requirements, Tabelle „Stufen- und Vergleichswörter“) und die Übersetzung `NachweisLesesicht.Zeile` → `Ergebniskarte.Daten` (mit `NachweisSatz`) anbinden.
- Nachzug aus Story 002 (2026-12-21): In der Leiste den Text der Brennpunkte-Pille mit Auslassungszeichen kürzen, wenn `OberflaecheMasse.brennpunkte_text_gekuerzt` gilt (vorläufige Lösung; offene Frage in Story 002).

- Dazu den Screenreader-Teil von Prognose AC-43 im Web-Build prüfen (Zeile wird vorgelesen, Muster ist Dekoration) und im Beleg notieren.
- Belege in `production/qa/evidence/` behalten, Namen wie im GDD.

---

## Out of Scope

- Story 024: Bogen und Hafenwahl
- Story 025: Brennpunkt-Belege aus dem Brennpunkte-Epic

---

## Files

- `production/qa/evidence/eo-ruhe.png`, `eo-brennpunkt.png`, `eo-querformat.png`, `eo-klein.png` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: UI
**Required evidence**: die vier Screenshots oben plus Beleg zu AC-44 in `production/qa/evidence/`.

**Status**: [x] `production/qa/evidence/story-023-eo-host-web/evidence.md`

---

## Dependencies

- Depends on: `production/epics/entscheidung/story-002-formeln-leiste-und-daumenbereich.md`, `production/epics/entscheidung/story-003-formeln-sheet-lage-und-zuziehen.md`, `production/epics/entscheidung/story-008-brennpunktliste-und-sonderlagen.md`, `production/epics/entscheidung/story-019-querformat-und-systemgeste.md`; Web-Belege (anderes Epic): `production/epics/web-plattform/story-005-safe-area.md`, `production/epics/web-plattform/story-009-querformat.md` (bis dahin headless gegen `FestePlattform`)
- Unlocks: None

---

## Stand 2026-12-22 (Einhängen, vor den Belegen)

Die Oberfläche hängt im Host (`src/host/host_oberflaeche.gd`, wenige Zeilen in `host.gd`). Teile:

| Teil | Commit | Inhalt |
|---|---|---|
| Host-Anschluss | e6a1007f | Oberfläche im Host, Abrechnungsbogen, Kontor |
| A | 7f4590c7 | Kontor-Zweig mit Inhalt, Textdatei `oberflaeche_texte.json`, Safe Area, Regeldaten Kredit/Grundsätze |
| B | f3c366e1 | Linien-, Schiffs-, Hafen-Panel, Infokarte, Brennpunktliste mit echter Quelle, `Karte.leiste_h_setzen` |
| C | 86904c84 | Brennpunkt-Sheet mit Prognose-Feldern, Texte `bm_*` |
| D | e118ffca | Leser je Snapshot für Linie, Schiff, Hafen, fremde Linie; Schiffs-Gründe |
| E | 7ca36318 | Investieren-Blatt mit Hafenwahl, Engpass-Felder, Maus-Filter (Root `IGNORE`) |
| F | ee8bd777, 3450a803 | Leser-Tests mit Fake-Register; Liste, Hafenwahl und Kauf-Streifen des Investieren-Blatts |

Eigene Läufe: EO + Host + Web-Plattform 779 grün (nach 3450a803).

Offen:
- **Blockiert (fremdes Epic):** Kein Produktionscode ruft `Spielstand.journal_bauen`; nach der Gründung lehnt der Kern Spielerkommandos mit `nicht_gesichert` ab. Fehlerbehebung in eigener Session; der Ende-zu-Ende-Test „Kai kaufen“ wartet darauf.
- Belege dieser Story (`eo-ruhe.png`, `eo-brennpunkt.png`, `eo-querformat.png`, `eo-klein.png`, AC-44): brauchen einen Web-Build mit Startwelt und Host.
- Linienname und Lage als Wortlaut, Schiffsklasse, KI-Name: keine Lesesicht liefert sie.
- Vorläufige Wortlaute ohne GDD-/UX-Quelle: `eo_inv_weiter`, `eo_inv_kai_titel`, `eo_inv_region_titel`, `eo_inv_schiff_titel`, `eo_inv_preis`, `eo_inv_kai_zahl`; `bm_art_0` „Engpass“, `bm_art_2` „Linie aus dem Takt“ (Artnamen aus Regel 5).
- Eigene Entscheidungen (Empfehlung übernommen, Auftrag des Koordinators): Karten-Treffer am Ort mehrerer Brennpunkte nimmt den ranghöchsten, Hafen vor Linie; `frei` = unzugeteilte plus ausscheidende Schiffe der Linie; Obergrenze des Schiffszählers = zugeteilt + frei + 1; „hohl“ = Hafen mit `kais_max` Kais; nächste Region = erste nicht erschlossene in Weltdaten-Reihenfolge.

## Stand 2026-12-22 (Belege, dritter Lauf)

Commits: 35453088 (Hafennamen aus `welt_namen.json`, vorläufige Texttabelle bis zur Lokalisierungs-ADR), c23fd352
(Prognose-Zeile im Linien-Panel), 1328b18d (Brennpunkt-Sheet: Feldnamen, „Maßnahme bestätigen“, Feld- und Knopfhöhen,
`n_felder`; Belegszene `?szene=eo_oberflaeche&fall=ruhe|brennpunkt|klein`). Belege in
`production/qa/evidence/story-023-eo-host-web/` (`evidence.md`, `stamp.txt`).

| AC | Stand |
|---|---|
| AC-35 | `eo-ruhe-drei-brennpunkte.png`: drei gleich breite Felder der Leiste, „3 Brennpunkte“. Belegszene ohne Kartenbild und ohne Safe Area; Leiste noch im Grundstil, nicht als Pillen. Teilweise. |
| AC-36 | `eo-brennpunkt.png`: alle Bedienelemente unter `daumen_oben` (Linie eingezeichnet, 540 dp ohne Safe Area; 506 dp mit `safe_u` 34 im Test), Prognose als Wort, kein Zinnober. Sheet-Kopf und Messing-Muster fehlen noch. Teilweise. |
| AC-39 | `eo-querformat.png` (echter Host, Hinweis über allem) und `eo-klein.png` (320 × 568, keine Überlappung). Erfüllt bis auf K10 (`zeile_h` 80 fehlt). |
| AC-44 | Schriftgröße gleich (16 dp auf beiden Bildern); zweizeilig nur in geteilter Knopfzeile, dafür fehlt ein Bild. Offen. |

Verdict: bleibt In Progress. Offen: Sheet-Kopf (Titel, Beleg-Zeile), Messing-Muster vor der Stufe, K10, Pillen-Stil
der Leiste und Knöpfe, AC-44-Bild, vorläufige Feldnamen „Linie {kennung}“ und „Takt ändern statt {alt} h“ (keine
Lesesicht für Liniennamen und Taktstunden je Stufe).

## Stand 2026-12-23

Belege vollständig, Status In Review.

**Maßabweichung durch die Schrift akzeptiert (Entscheidung des Nutzers, 2026-12-23, am Vergleichsbild: „Heutige behalten“).**
Das Spiel behält die heutige Schrift. Damit gilt als angenommen: Die Pille „3 Brennpunkte“ misst 118 statt 112 dp (AC-35), und
`daumen_oben` liegt mit Safe Area bei 446 statt 506 dp (AC-36; in der Belegszene ohne Safe Area 480 statt 540).

Noch im Review zu entscheiden: Im Querformat scheint die Karte abgedunkelt durch (AC-39, „nur der Hinweis“).

| Kriterium | Bild in `production/qa/evidence/story-023-eo-host-web/` |
|---|---|
| AC-35 | `eo-ruhe-drei-brennpunkte.png` (Belegszene), `eo-ruhe.png` (Spiel, ohne Brennpunkte) |
| AC-36 | `eo-brennpunkt.png` mit eingezeichneter Linie bei `daumen_oben` |
| AC-39 | `eo-querformat.png` (Spiel), `eo-klein.png` |
| AC-44 | `eo-klein-geteilt.png` |

Screenreader-Teil von Prognose AC-43, geprüft im Web-Build: nicht erfüllt. Der Barrierefreiheitsbaum des Browsers enthält nur
die Zeichenfläche, keinen Text der Oberfläche; ein Screenreader kann die Prognose-Zeile dort nicht vorlesen. Das betrifft das
ganze Spiel im Web und ist als OQ-3 im GDD der Entscheidungs-Oberfläche bis Alpha offen (ADR-0009, Abschnitt 10).

## Ursache der beiden Maße (2026-12-23)

Beide Abweichungen kommen allein von der Schrift. Die Belegszene hat unten keine Safe Area: Dort entspricht 540 dp den
506 dp der Spec (810 − 304), und das gemessene 480 entspricht 446. Formeln und Code stimmen mit GDD und UX-Spec überein. Das Projekt hat
keine eigene Schrift; das Spiel nutzt die Standardschrift von Godot (Open Sans SemiBold). Die UX-Specs sind in Liberation
Sans Regular gemessen. Gemessen mit `Font.get_string_size` bei 13 dp:

| Text | Platz | Open Sans SemiBold | Liberation Sans Regular |
|---|---|---|---|
| „3 Brennpunkte“ in der Pille | 90 dp | 94 dp, Pille 118 | 84 dp, Pille gleich breit |
| „10 Brennpunkte“ in der Pille | 90 dp | 102 dp | 91 dp |
| „Plus · mittel · lohnt ab einem halben Tag · vorläufig“ | 293 dp | 318 dp, `zeile_h` 80, `daumen_oben` 446 | 293 dp, `zeile_h` 60, `daumen_oben` 506 |

Ohne Reserve: Die Prognose-Zeile füllt ihren Platz auch in Liberation Sans ganz aus, und „10 Brennpunkte“ passt um 1 dp nicht.
Der Vorschlag, eine Projektschrift mit den Maßen von Liberation Sans einzuführen, ist abgelehnt (Entscheidung des Nutzers,
2026-12-23: „Heutige behalten“). Die Schriftfamilie ist als HB-OQ-3,
BP-OQ-4 und PB-OQ-3 offen (`art-director`). An GDD und UX-Specs ist dafür nichts zu ändern.

Probe im Web-Bau mit Liberation Sans Regular als Standardschrift, sonst unverändert: drei gleich breite Pillen, Felder 56 dp
hoch, `daumen_oben` 540 in der Szene, also 506 mit Safe Area. Bild `production/qa/evidence/vorschlag-schrift-023-2026-12-23.png`
(je Paar links heute, rechts Probe: Ruhe, Brennpunkt-Sheet, Hafen-Panel). Die Schrift wirkt dünner als heute. Auf der Karte
änderte sich nur die Schriftart; die Größe der Kartenschrift bleibt fest (Entscheidung des Nutzers 2026-12-23). Die Karte ist
in der Probe nicht aufgenommen; Beschriftung und Überlappung dort wären vor einem Wechsel zu prüfen.
