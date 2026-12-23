# Story 020: Beleg Frachtpunkte: Linienfilter, Schwinden, reduzierte Bewegung und Zeitraffer

> **Epic**: Karte und Netzdarstellung
> **Status**: In Review
> **Layer**: Presentation
> **Type**: Visual/Feel
> **Estimate**: M
> **Manifest Version**: 2026-12-20
> **Last Updated**: 2026-12-23

## Context

**GDD**: `design/gdd/karte-und-netzdarstellung.md` (States „Linienfilter“, „Lauf“, „Rückkehr-Einsetzen“); übertragen aus `design/gdd/fracht-und-nachfrage.md` AC-61 bis AC-64 (Fracht-Epic: „brauchen ein Presentation-Epic“)
**Requirement**: `TR-karte-008` (Linienfilter), `TR-karte-011` (reduzierte Bewegung)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Belegt die Frachtpunkte in Bewegung: nur die Ladung der gewählten Linie im Linienfilter, das 200-ms-Schwinden beim Laden eines eigenen Schiffs, Stufenwechsel ohne Übergang bei reduzierter Bewegung, keine Punkte im Lauf und Ruhe ohne Akzente über einen Spieltag.

**ADR Governing Implementation**: ADR-0007: Darstellung (§1, §5 Übergänge); ADR-0009: Web-Plattform-Bündel (§7 reduzierte Bewegung)
**ADR Decision Summary**: Übergänge lösen Render-on-Demand aus; reduzierte Bewegung liest die Karte nur als wirksamen Wert.
**ADR Version**: 2026-12-11 (ADR-0007); 2026-12-14 (ADR-0009)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Bildfolge mit festen Zeitpunkten (000/100/200 ms) über injizierte Zeit im Web-Build aufnehmen; Bildschirmaufnahme `webm` über das Playwright-Plugin.

**Control Manifest Rules (this layer)**:
- Required: Reduzierte Bewegung nur über den wirksamen Wert.

---

## Acceptance Criteria

*Übertragen aus `design/gdd/fracht-und-nachfrage.md`, Wortlaut unverändert:*

- [x] **Fracht AC-61** (Visual) **GIVEN** Netz `WP` mit wartender Ladung nach AC-41 und Linie L gewählt, **WHEN** der Screenshot `fn-linienfilter.png` entsteht, **THEN** zeigen die Häfen von L nur die Punkte, deren Wegplan L nennt, getrennt nach `hin` und `rueck`; alle übrigen Häfen sind abgedeckt wie beim Brennpunkt. Im Ruhebetrieb (`fn-linienfilter-aus.png`) zeigt die Karte keine Nachfrage je Linie.
- [x] **Fracht AC-62** (Visual) **GIVEN** einen Hafen mit 600 TEU, von denen ein eigenes Schiff 240 lädt, **WHEN** die Bildfolge `fn-schwinden-000ms.png`, `fn-schwinden-100ms.png`, `fn-schwinden-200ms.png` (ab Ladebeginn) entsteht, **THEN** zeigt 000 ms 5 Punkte, 100 ms einen Zwischenstand, 200 ms 3 Punkte ohne Restbewegung. Lädt ein fremdes Schiff, wechselt die Stufe ohne Übergang. Eine neue Ladung, die eine Stufe überschreitet, lässt den Punkt ohne Übergang erscheinen.
- [x] **Fracht AC-63** (Visual) **GIVEN** dieselbe Szene, **WHEN** bei reduzierter Bewegung (`fn-reduziert.png`) und im Zeitraffer (`fn-zeitraffer.png`, `fn-zeitraffer-rueckkehr.png`) aufgenommen wird, **THEN** wechselt bei reduzierter Bewegung die Stufe ohne Übergang; im Zeitraffer sind keine Frachtpunkte zu sehen, und in der Rückkehr-Ansicht stehen sie mit dem Endstand und die Summe abgelieferter TEU.
- [x] **Fracht AC-64** (Visual) **GIVEN** einen Verlauf von 1 Spieltag bei 10-facher Geschwindigkeit, **WHEN** eine Bildschirmaufnahme `fn-ruhe.webm` mit Ereignisprotokoll entsteht, **THEN** gibt es bei Entstehung, Ablieferung und Wandern keinen Akzent, kein Symbol und keine Bewegung außer Stufenwechseln und dem 200-ms-Schwinden.

---

## Implementation Notes

- Schwinden 200 ms nur, wenn ein eigenes Schiff lädt (Lesesicht Schiffe: Ladebeginn); sonst Stufenwechsel ohne Übergang.
- Die Summe abgelieferter TEU in der Rückkehr-Ansicht gehört System 16; die Karte liefert nur die Punkte mit Endstand. Für AC-63 ist das Zeitraffer-Epic nötig.
- Sign-off `art-director` in der Evidence-Datei.

---

## Out of Scope

- Story 019: Stufen und Umriss
- Zeitraffer-Epic: Summe abgelieferter TEU in der Rückkehr-Ansicht

---

## Files

- `src/anzeige/karte/ebene_fracht.gd`
- `production/qa/evidence/fn-linienfilter.png`, `fn-linienfilter-aus.png`, `fn-schwinden-000ms.png`, `fn-schwinden-100ms.png`, `fn-schwinden-200ms.png`, `fn-reduziert.png`, `fn-zeitraffer.png`, `fn-zeitraffer-rueckkehr.png`, `fn-ruhe.webm` (neu)
- `production/qa/evidence/karte-020-evidence.md` (neu, mit Sign-off)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Visual/Feel
**Required evidence**: die Aufnahmen oben + Sign-off in `production/qa/evidence/karte-020-evidence.md`.

**Status**: [~] `production/qa/evidence/karte-020-evidence.md`; nur Bildabnahme offen

---

## Dependencies

- Depends on: `production/epics/karte/story-019-beleg-frachtpunkte-stufen.md`, `production/epics/karte/story-012-abdeckung-hafenauswahl-hafenwahl-linienfilter.md`, `production/epics/karte/story-014-lauf-im-zeitraffer.md`
- Depends on (anderes Epic): Rückkehr-Ansicht im Epic Zeitraffer, Rückkehr, Logbuch (für AC-63, letzter Teil)
- Unlocks: None

---

## Completion Notes

**Nachtrag 2026-12-22 (AC-63 und AC-64 geprüft)**: Kein neuer Karten-Code nötig; beide ACs bleiben offen.
- AC-63: Der Karten-Anteil ist belegt (`fn-reduziert.png`, `fn-zeitraffer.png`, `fn-zeitraffer-rueckkehr.png`). Die Summe
  abgelieferter TEU gehört in die Rückkehr-Ansicht `RueckkehrHalbblatt` (`src/anzeige/zeitraffer/`, Zeitraffer-Session),
  nicht in die Karte und nicht in die Entscheidungs-Oberfläche. Dort fehlt: eine Zeile „abgeliefert {n} TEU“ und deren
  Datenquelle. Die Quelle gibt es: `FrachtLesesicht.abgeliefert_gesamt(besitzer)`; die Summe des Besuchs ist der Wert bei
  der Rückkehr minus dem Wert bei `gesehen_bis_s` (Besuchsgrenze). An die Zeitraffer-Session zu melden (über den Koordinator), nicht selbst gebaut.
- AC-64: **nicht gemessen.** Kein Gerätethema: Ein Spieltag sind 86 400 s Weltzeit, bei 10-facher Geschwindigkeit also
  2,4 h Wanduhr, mit echtem Kern und Ereignisprotokoll (ungeprüft: dass Weltzeit bei 1× Wanduhrzeit ist und dass es einen
  10×-Modus gibt). Eine Web-Route, die Karte, Kern und Ereignisprotokoll gemeinsam
  über einen Tag laufen lässt, gibt es nicht (der Produktweg `einstieg_produkt` hat keinen Zeitfaktor). Möglicher Weg:
  Beleg-Szene mit echtem Kern (Fracht, Schiffe) und injizierter Zeit, Bildfolge plus Ereigniszeilen in der Konsole, als
  Abweichung von „webm“ vermerkt. Bis dahin belegen nur die Unit-Tests, dass die Karte bei Entstehung, Ablieferung und
  Wandern keinen Akzent setzt.

**Stand**: 2026-12-22
**Verdict**: BLOCKED (bleibt In Progress). ACs 2/4: AC-61 und AC-62 erfüllt; AC-63 im Karten-Anteil (Summe der Rückkehr-Ansicht
gehört dem Zeitraffer-Epic); AC-64 offen (Aufnahme über einen Spieltag mit echtem Kern).
- Schwinden in `src/anzeige/karte/karte.gd` (`_schwindende`, `_eigenes_schiff_am_kai`): sinkt die Punktzahl, während ein
  eigenes Schiff am Kai liegt, blenden die wegfallenden Punkte in `schwinden_ms` (200) aus; fremdes Schiff, steigende Ladung
  und reduzierte Bewegung ohne Übergang; nach `ende()` der Endstand ohne Schwinden. `ebene_fracht.gd` unverändert.
- Linienfilter (aus Story 016) nur belegt.
- Tests: `tests/unit/karte/karte_fracht_schwinden_test.gd` (5). Belege `fn-*.png`, Lupen in `production/qa/evidence/karte-020/`.
- Abweichung: Ladebeginn = eigenes Schiff `AM_KAI` am Hafen (die Lesesicht Schiffe kennt kein Ladeereignis).

**Nachtrag 2026-12-23** (gilt vor dem älteren Verdict oben): AC-63 erfüllt (Beleg aus dem Spieler-Bau). AC-64 durch Test über einen ganzen Spieltag und 45 s Aufnahme belegt; die Aufnahme ist kürzer als verlangt, die Abweichung ist nicht angenommen. Status „In Progress“.

**Nachtrag 2026-12-23, Tagesaufnahme** (gilt vor allem darüber): AC-64 ohne Abweichung erfüllt. `fn-ruhe.webm` zeigt den ganzen Spieltag bei
10-facher Geschwindigkeit (8 640 s) mit Ereignisprotokoll `karte-020/fn-ruhe-protokoll.txt`, 0 Verstöße. Alle vier ACs belegt, offen ist
nur die Bildabnahme durch einen Menschen. Status „In Review“.
