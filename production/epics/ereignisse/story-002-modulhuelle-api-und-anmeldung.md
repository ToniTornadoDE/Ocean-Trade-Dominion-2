# Story 002: Modulhülle, Ereignisarten und Anmeldung beim Kern

> **Epic**: Ereignisse (klein)
> **Status**: Complete
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-14

## Context

**GDD**: `design/gdd/ereignisse.md` (Core Rule 2; Interactions with Other Systems; AC-9)
**Requirement**: `TR-ereignisse-002`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Das System tritt beim Kern als Unterklasse von `Fachsystem` mit dem Schlüssel `ereignisse` auf, an letzter Stelle der Systemordnung. Es meldet die drei Ereignisarten `ereignis_planen`, `ereignis_beginn` und `ereignis_ende` nur mit Namen an; IDs und Phasen stehen in der Regeldatei der Ereignisarten. Über `apis_verdrahten` holt es die `FrachtApi` für `nachfrage_faktor`. Diese Story baut die Hülle mit Rümpfen; die Wirkung folgt in Story 007 und 008.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§1, §5, §8)
**ADR Decision Summary**: `@abstract`-Basisklasse `Fachsystem`, Registrierung über `Kern.modul_registrieren`, zweiphasige Verdrahtung über `ApiRegister`, Ereignisarten nur mit Namen.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: `@abstract` (seit 4.5) in eigener Zeile vor `class_name`; jede Überschreibung mit typisierter Rückgabe hat in allen Pfaden ein explizites `return` (4.7).

**Control Manifest Rules (this layer)**:
- Required: Erbt von `Fachsystem`; Verdrahtung nur in `apis_verdrahten(register)`; nur `*Api`-Typen anderer Systeme nennen
- Forbidden: Ereignisart-IDs und Phasen im Code; Signale, `call_deferred`, Autoloads; `OS`, `Time`, `Engine`, `Node`
- Guardrail: keine Methode länger als 40 Zeilen, Zyklomatik höchstens 10

---

## Acceptance Criteria

*Aus `design/gdd/ereignisse.md`, auf diese Story zugeschnitten:*

- [ ] **AC-9** GIVEN die Registrierung der Ereignisarten im Kern, WHEN sie gelesen wird, THEN hat `ereignis_planen` Phase 3, `ereignis_beginn` und `ereignis_ende` haben Phase 4.

---

## Implementation Notes

- `kommandoarten()` ist leer: Ereignisse besitzt keine Kommandoart.
- `fehlerzaehler()` liefert den eigenen Zähler F (ADR-0005 §13); F geht nie über `Kern.fehler_melden` in E.
- Die Regeldatei der Ereignisarten erhält die drei Einträge mit IDs und Phasen (Manifest: ID-Block `ereignis_*`).
- Ein Test registriert das Modul im Testgerüst und prüft, dass der Start mit belegter Stelle `ereignisse` gelingt.

---

## Out of Scope

- Story 006: Zustandsabschnitt
- Story 007: Weltplan und Planen
- Story 008: Beginn und Ende mit `nachfrage_faktor`

---

## Files

- `src/systeme/ereignisse/ereignisse.gd`
- `src/systeme/ereignisse/ereignisse_api.gd`
- `assets/data/regeldaten/quelle/regeldaten_quelle.json` (Abschnitt `ereignisse`, Liste `ereignisarten`, Version 3) und die Werkzeugausgabe `assets/data/regeldaten/regeldaten.json`, `abdruecke.json`
- `tests/integration/weltdaten/weltdaten_mvp_bestand_test.gd` (nur die Versionszahl: drei Versionen)
- `tests/unit/ereignisse/ereignisse_anmeldung_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/ereignisse/ereignisse_anmeldung_test.gd` — must exist and pass

**Status**: [x] Created, 16 Tests grün

---

## Dependencies

- Depends on: `production/epics/simulationskern/story-008-fachsystem-basis-und-modul-registrieren.md`, `production/epics/ereignisse/story-001-regeldaten-laden-und-pruefen.md`
- Unlocks: `production/epics/ereignisse/story-003-testgeruest-fixtures-und-doubles.md`, `production/epics/ereignisse/story-006-zustandsabschnitt-schreiben-lesen.md`

---

## Completion Notes (dev-story, 2026-12-14)

**AC-9** belegt durch `tests/unit/ereignisse/ereignisse_anmeldung_test.gd`: `test_ac9_regeldatei_traegt_die_phasen_der_drei_ereignisarten` (3, 4, 4 aus der echten `regeldaten.json`), `test_ac9_regeldaten_lesen_die_phasen_wie_der_kern`, `test_ac9_regeldatei_ids_sind_der_block_40_bis_42`. Dazu Anmeldung an letzter Stelle, Start gelingt, Start scheitert ohne FrachtApi und bei zweitem Modul, F getrennt von E, Scans (keine IDs/Phasen, keine fremde Klasse, keine verbotenen Wörter).

**Eigene Entscheidungen**
- Regeldatei: Liste `ereignisarten` (`name`, `id`, `phase`, Texte) im Abschnitt `ereignisse` der Quelle; IDs 40, 41, 42 nach ADR-0005 §5. Werkzeuglauf `bauen.gd` im selben Arbeitsstand; **Regeldatenversion 2 auf 3** (das Werkzeug verlangt es bei geändertem Abschnitt). `weltdaten_mvp_bestand_test.gd` nur bei der Versionszahl angepasst; Lagen, Häfen, Distanzen, Bögen unverändert.
- `EreignisseApi` ist abstrakt und ohne Methoden (die Matrix erlaubt keinen Aufruf an Ereignisse; Lesesicht kommt mit Story 009).
- Abschnitt ist vorläufig leer (Version 1, nimmt nur leere Daten an), wie bei Schiffe; Story 006 füllt ihn. Rümpfe von `ereignis_behandeln`: bekannte Arten tun nichts, fremde zählen in F.

**Offen / Befunde**
- `src/welt/lader.gd` reicht `ereignisarten` nicht an `Regeldaten.ereignisphasen()` weiter (`Regeldaten.new` ohne Phasen), und `WeltSchema`/Lader prüfen die Liste nicht (ADR-0005 §5: doppelte IDs/Namen, Phase 255, ID 65535, fehlende Namen). Nicht Teil von AC-9; der Test liest die Datei selbst. Folge-Story nötig, sonst laufen die drei Arten im echten Start ohne Phase.
- **Befund Lader behoben (2026-12-14, Bahn V):** Der Lader reicht `ereignisarten` jetzt an `Regeldaten.ereignisphasen()` weiter, `WeltSchema` kennt die Liste, und die Prüfung nach ADR-0005 §5 läuft beim Laden. Festgehalten als AC-B1 in `production/epics/ereignisse/story-013-integration-fracht-und-datenwechsel.md` (abgehakt, Beleg `tests/unit/ereignisse/ereignisse_arten_lader_test.gd`).
- Koordinator: Regeldatenversion ist jetzt 3.
