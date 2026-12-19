# Story 030: `LinienSicht`-Taktdaten für die Takt-Teile der Brennpunkte (B29)

> **Epic**: Liniennetz und Takt
> **Status**: Complete
> **Layer**: Core
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-19 (angelegt durch den Koordinator; ausgegliedert aus einstieg/006 AC-3, Befund B29)

## Context

**GDD**: `design/gdd/liniennetz-und-takt.md`, `design/gdd/brennpunkte.md`
**ADR Governing Implementation**: ADR-0005 §8 (Register-Adapter lesen das `LesesichtRegister` des Verlaufs)

**Engine**: Godot 4.7.2 | **Risk**: LOW
**Engine Notes**: Keine Post-Cutoff-API; nur GDScript und `RefCounted`.

Befund B29, bestätigt in einstieg/006: `BrennpunkteQuellenRegister.takt_teile` bleibt leer. Der Grund: `LinienSicht` trägt nur `takt_h` (Stunden, gerundet), die mittleren Abstände in Stunden und `frei_ab_*`. Für `teil_mittel`, `teil_frueh` und `teil_still` fehlen je Richtung Summe, Anzahl und Fenster der Abstände, der kleinste Abstand, die letzte Abfahrt (in Sekunden) sowie `takt_s`.

---

## Acceptance Criteria

- [x] **AC-1 Taktdaten in der Lesesicht.** `LinienSicht` stellt je Richtung die Werte bereit, die `teil_mittel`, `teil_frueh` und `teil_still` brauchen: Summe, Anzahl und Fenster der Abstände, den kleinsten Abstand, die letzte Abfahrt in Sekunden und `takt_s`. Die bestehenden Felder bleiben unverändert.
- [x] **AC-2 Takt-Teile.** Bei einer Linie mit Taktproblem ist `BrennpunkteQuellenRegister.takt_teile` nicht leer, und der Takt-Brennpunkt hat Schwere größer 0. Belegt durch einen Integrationstest mit echten Systemen über den im Host verdrahteten Adapter (einstieg/006).
- [x] **AC-3** Der Liniennetz-Scan (liniennetz/027) und der Determinismus-Lauf bleiben grün.

---

## Implementation Notes

- Werte in Sekunden als Ganzzahl, wie im Kern üblich; keine Gleitkommawerte in die Lesesicht.
- Die Brennpunkte-Seite (`takt_teile` im Adapter) liest nur die neuen Felder; Formeln bleiben in Brennpunkte.

## Out of Scope

- Änderungen an `design/` und `docs/`; Verdrahtung im Host (einstieg/006).

## Files

- `src/systeme/liniennetz/**` (Lesesicht)
- `src/systeme/brennpunkte/**` (nur `takt_teile` im Register-Adapter, falls nötig)
- `tests/integration/einstieg/` oder `tests/integration/liniennetz/` (neuer Test)

## Test Evidence

**Story Type**: Integration
**Status**: [x] `tests/unit/liniennetz/liniennetz_lesesicht_takt_test.gd` (5), `tests/integration/liniennetz/liniennetz_takt_teile_test.gd` (5)

## Dependencies

- Depends on: `production/epics/einstieg/story-006-brennpunkte-adapter-im-host.md`, `production/epics/liniennetz/story-029-linie-enums-in-api-und-lesesicht.md`
- Unlocks: None

---

## Completion Notes

**Stand 2026-12-19, In Review.**
- `LiniennetzLesesicht.LinienSicht` trägt neu: `takt_s`, `abstaende_fenster_n`, `lage_schwelle_pm`, je Richtung `abstaende_*` (Fenster als Kopie), `abstaende_summe_*`, `abstaende_anzahl_*`, `abstand_kleinster_*` und `letzte_abfahrt_*`. Alles Ganzzahlen in Sekunden, `KEINE` bei leerem Fenster oder ohne Abfahrt. Bestehende Felder unverändert.
- `BrennpunkteQuellenRegister.takt_teile` liefert je Richtung `teil_mittel`, `teil_frueh`, `teil_still` (Hin, dann Zurück) über `BrennpunkteFormeln`; leer bei unbekannter Linie, ohne Liniennetz-Sicht oder bei unbekannter Stufe. `t_jetzt` ist `gueltig_ab_s` der Sicht. Der Adapter bekam keinen neuen Konstruktor-Parameter: N und Schwelle kommen aus der Sicht.
- Die neuen Felder stehen nur in der Lesesicht, nicht im Abschnitt des Liniennetzes; die Prüfsumme ändert sich nicht (Test: Lesen ändert die Summe nicht; Golden-Run, Determinismus und Liniennetz-Scan grün).
- AC-2 läuft über `EchterKernAufbau` und die Adapter-Verdrahtung aus einstieg/006; 030 wird nach 006 committet.
- Review-Nachzug: Der Integrationstest prüft alle sechs Teile exakt nach GDD-Tabelle AC-4 (1067, 0, 1389 für Hin; 1000, 1000, 0 für Zurück) und wurde bei vertauschten Richtungen im Adapter rot. Dazu Grenzfälle (N−1 Einträge, eine Abfahrt bei leerem Fenster, unbekannte Stufe). `teil_frueh` nutzt jetzt `abstand_kleinster_*`. `abstaende_fenster_n` und `lage_schwelle_pm` bleiben je Linie in `LinienSicht`, damit die Kopie einer Linie für den Adapter allein genügt.

**Offene Punkte (nicht umgebaut):**
- Der Sichtaufbau ist O(Linien²) (Kopien beim Lesen je Linie); bei der heutigen Linienzahl (max. 12) unkritisch.
- Doku-Befund: Die GDD-Formel `teil_still` nennt die Bedingung `> 2·takt_s` nicht (Tabelle AC-4: 43200 s ergibt 0, 43201 s ergibt 1000); der Code setzt sie. `design/` nicht angefasst.

Abschluss (Koordinator, 2026-12-19): Unabhängiges Review CHANGES REQUESTED (Werte und Reihenfolge der Teile ungetestet); behoben: exakte Werte aller sechs Teile nach der GDD-Testtabelle mit verschiedenen Fenstern je Richtung, Vertauschung von Hin und Zurück rot gesehen, Grenzfälle ergänzt, `abstand_kleinster_*` in `teil_frueh` genutzt. Einstieg/006 ist committet (3a101cbc), AC-2 läuft über dessen Verdrahtung. Nachlauf: tests/unit/liniennetz, tests/integration/liniennetz, tests/unit/brennpunkte, tests/integration/brennpunkte grün; Prüfsumme unberührt. Offen: Sichtaufbau O(Linien²), GDD-Formel `teil_still` ohne `> 2·takt_s` (Doku). Status Complete.
