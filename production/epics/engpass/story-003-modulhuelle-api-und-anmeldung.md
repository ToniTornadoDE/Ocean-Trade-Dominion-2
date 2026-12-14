# Story 003: Modulhülle `Engpass`, `EngpassApi` und Anmeldung beim Kern

> **Epic**: Engpass und Grundsätze
> **Status**: Complete
> **Layer**: Core
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-14

## Context

**GDD**: `design/gdd/engpass-und-grundsaetze.md` (Regeln 3 bis 6 und 12, Kommandos, Interactions; AC-28 Teil Registrierung)
**Requirement**: `TR-engpass-002`, `TR-engpass-005`, `TR-engpass-007`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Das System tritt beim Kern nur als Unterklasse von `Fachsystem` auf. Die Story baut die Hülle `Engpass` mit den Pflichtmethoden aus ADR-0005, die abstrakte `EngpassApi` und die Anmeldung der Kommandoart `grundsatz_setzen` (nur der Name). Die Fachlogik folgt in den Folgestories; hier sind die Methoden Rümpfe, die einen leeren Zustand lesen und schreiben. Die `EngpassApi` muss vor den Doubles stehen, die Unterklassen von ihr sind: dem `EG-Double` des Epics `schiffe` und dem `EngpassApi`-Double aus Fracht (`production/epics/fracht/story-019-ladung-holen-regeln-und-teilen.md`).

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§1, §4, §8)
**ADR Decision Summary**: Jedes Fachsystem erbt von der `@abstract`-Basisklasse `Fachsystem`, wird über `Kern.modul_registrieren` an der festen Stelle der Systemordnung angemeldet, meldet Kommandoarten nur über `kommandoarten()` an und bietet anderen Systemen nur eine abstrakte `*Api` an.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: `@abstract` (4.5) steht in eigener Zeile vor `class_name`, abstrakte Methoden haben keinen Rumpf; jede Überschreibung mit typisierter Rückgabe hat in allen Pfaden ein explizites `return` (4.7). `mock()` nie auf `EngpassApi` selbst; Doubles sind konkrete Unterklassen.

**Control Manifest Rules (this layer)**:
- Required: Kommandoarten nur über `kommandoarten()` anmelden; Nummern stehen in den Regeldaten, im Code nur Namen
- Required: Ports und Objekte des Hosts per Konstruktor; fremde `*Api`-Objekte nur im Hook `apis_verdrahten` über das `ApiRegister` und nur in den Richtungen der Matrix (ADR-0005 §1, §8, Nachtrag 2026-12-12)
- Forbidden: Signale, `call_deferred`, Autoloads, `Node`, `OS`, `Time`, `Engine` in Fachsystemen; keine eigenen Ereignisarten

---

## Acceptance Criteria

*Aus `design/gdd/engpass-und-grundsaetze.md`, auf diese Story zugeschnitten:*

- [ ] **AC-28 (Teil Registrierung)** GIVEN die Kommandoregistrierung, WHEN sie gelesen wird, THEN enthält sie für dieses System genau `grundsatz_setzen`; `kais_setzen` ist kein Eintrag, nur Teilprüfung von `kai_kaufen`; kein Kommando nimmt ein Schiff.
- [ ] GIVEN das Modul im Kern des Testgerüsts, WHEN `ereignisarten()` gelesen wird, THEN ist die Liste leer (keine eigenen Ereignisse, keine Zufallsindizes).
- [ ] GIVEN `Engpass.new(...)` an der Stelle `engpass` der Systemordnung, WHEN der Kern startet, THEN gelingt der Start; ein zweites Modul mit demselben Schlüssel oder ein fehlendes Modul lässt ihn scheitern.
- [ ] `EngpassApi` ist abstrakt und enthält die Signaturen `kai_anfragen(schiff, hafen)`, `kai_freigeben(schiff, hafen)`, `kai_verlassen(schiff, hafen)`, Teilprüfung und Teilwirkung `kais_setzen(hafen, zahl)` und `lade_regeln(besitzer, hafen)`.

---

## Implementation Notes

*Aus ADR-0005 §1, §4, §8 und Key Interfaces:*

- Dateien: `src/systeme/engpass/engpass.gd` (erbt von `Fachsystem`) und `src/systeme/engpass/api/engpass_api.gd`. Die Hülle erbt von `EngpassApi` nicht; sie hält sie als Rolle über eine kleine Fassade oder implementiert die Methoden selbst (Entscheidung beim Bau, solange kein anderes System die konkrete Klasse nennt).
- `lade_regeln(besitzer, hafen)` liefert einen Wert mit genau drei Feldern, wie GDD Regel 12 und `TR-engpass-004` sie nennen: Wahl Beim Laden (`aelteste`, `direkt`, `wertvoll`), Höchstmenge (`kurz_teu` oder `KEINE`) und `umstieg_grenze_teu`. Das Streichen gebremster Welt-Ladung und die Ordnung macht Fracht selbst (Regel 12). Die Wortwahl „Streichen“ in Fracht Story 019 beschreibt also die Anwendung bei Fracht (siehe offene Punkte im Bericht).
- `kai_zugewiesen(schiff)` ruft die Hülle auf `SchiffeApi` (Epic `schiffe`). Schiffe hält `EngpassApi`, Engpass hält `SchiffeApi`. Den Zyklus löst die Verdrahtung in zwei Phasen (ADR-0005 §1, Nachtrag 2026-12-12): Engpass holt `SchiffeApi` im Hook `apis_verdrahten(register)` über das `ApiRegister`, nicht im Konstruktor. Die frühere Annahme `schiffe_verdrahten(api)` entfällt.
- Der Konstruktor erhält dieselbe `KernEinstellungen`-Instanz wie der Kern (nur lesen), `EngpassRegeldaten` (Story 001) und die Weltdaten-API für `start_kais`.
- Fehlaufrufe melden über `Kern.fehler_melden(art, schluessel)`; kein eigener Zähler.
- Schlüssel `engpass`, Version 1, Systemordnung: vierte Stelle. Der Startzustand ist leer.

---

## Out of Scope

- Story 004: Doubles und Fixtures
- Story 008 bis 010: Verhalten der Aufrufe
- Story 011 bis 012, 015 bis 016: Prüfketten und Wirkungen der Kommandos
- Story 006: Feldreihenfolge des Abschnitts

---

## Files

- `src/systeme/engpass/engpass.gd`
- `src/systeme/engpass/api/engpass_api.gd`
- `src/systeme/engpass/api/lade_regeln.gd` (neu: Wert mit drei Feldern, Regel 12)
- `tests/integration/engpass/engpass_modulvertrag_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/engpass/engpass_modulvertrag_test.gd` — must exist and pass

**Status**: [x] Created, 13 Tests grün

---

## Dependencies

- Depends on: `production/epics/simulationskern/story-008-fachsystem-basis-und-modul-registrieren.md`, `production/epics/simulationskern/story-007-kern-einstellungen.md`, `production/epics/engpass/story-001-regeldaten-pruefen.md`; `production/epics/schiffe/story-007-modulhuelle-api-und-anmeldung.md` (`SchiffeApi` mit `kai_zugewiesen(schiff)`; beide Systeme holen die API des anderen in `apis_verdrahten`, ADR-0005 §1)
- Unlocks: `production/epics/engpass/story-004-testgeruest-fixtures-und-doubles.md`, `production/epics/engpass/story-005-datenmodell-kai-paar-und-grundsaetze.md`
- Vermerk 2026-12-13 (technical-director): Die Abhängigkeit auf Schiffe Story 007 ist echt und bleibt bestehen, denn diese Hülle holt im Hook `apis_verdrahten` eine typisierte `SchiffeApi`. Den früheren Zyklus mit Schiffe Story 007 löst die Gegenrichtung: Schiffe Story 007 hängt nicht mehr am Epic `engpass`, weil sie `EngpassApi` nicht braucht. Schiffe Story 006 und die Integrationsstories von Schiffe warten nur noch auf diese Story, nicht auf das ganze Epic.

---

## Completion Notes

**Abgeschlossen**: 2026-12-14. Alle 4 AC durch `tests/integration/engpass/engpass_modulvertrag_test.gd` belegt (13 Tests grün); Architektur-Scan und `fehler_melden`-Test einzeln grün.

**Entscheidungen**
- `Engpass._init(einstellungen, regeldaten, welt: WeltLeser)`; `SchiffeApi` nur im Hook `apis_verdrahten`; Fork-Kopie unverdrahtet.
- `EngpassApi` mit `enum Antwort { AM_KAI, WARTEN }` (vorläufig, Story 008); Teilprüfung heißt `kais_setzen_pruefen(hafen, zahl) -> PruefErgebnis`; `lade_regeln` liefert `LadeRegeln` (wahl, hoechstmenge_teu, umstieg_grenze_teu; `KEINE = -1`).
- Hülle implementiert die API über die innere Fassade `Aufrufe`, kein anderes System nennt die konkrete Klasse.
- `kommando_pruefen` lehnt `grundsatz_setzen` mit `nicht_umgesetzt`, fremde Arten mit `unbekannte_art` ab.

**Offen**: `kais_setzen(hafen, zahl)` hat laut Story keinen Besitzer-Parameter, das GDD setzt `kais` aber je Besitzer; Story 012 klärt das. `wert_ersatz` fehlt in der API (Story 018). Kein `/code-review`-Lauf nach SKILL.md, nur Selbstprüfung.
