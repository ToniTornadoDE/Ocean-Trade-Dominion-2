# Story 007: Besuchsauslöser im Host und Sicherung vor dem Sicherungspunkt

> **Epic**: Test-Messung
> **Status**: In Progress
> **Layer**: Feature
> **Type**: Integration
> **Estimate**: M
> **Manifest Version**: 2026-12-21
> **Last Updated**: 2026-12-22 (Host-Baustein, Commit f2d65ce5)

## Context

**GDD**: `design/gdd/test-messung.md` (Regel 3: drei Auslöser, höchstens ein Satz je Laden oder Weltstart, Anhängen vor dem Sicherungspunkt am Ende des Nachholens)
**Requirement**: `TR-messung-003`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§7, Schreibweg und Zeitpunkt); ADR-0002 §15, §16; ADR-0003 §2
**ADR Decision Summary**: Der Host meldet die Quelle `messung` vor `laden_starten` an; die Quelle erhält ihren Wert mit `laden(wert)` nach gelungenem Laden bzw. bei der Gründung vor `welt_angelegt`. Ein Eigentümer, der zur Gründung selbst einen Wert anhängt, hängt ihn erst nach `laden` an.
**ADR Version**: ADR-0005 2026-12-11; ADR-0002 2026-12-20; ADR-0003 2026-12-14

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Web: Sichern beim Verstecken ist unzuverlässig; die Story verlässt sich nicht darauf.

**Control Manifest Rules (this layer)**:
- Required: Der Host meldet jede Quelle vor `laden_starten` mit `eigenabschnitt_anmelden` an; nur die drei reservierten Schlüssel, je einer (Foundation, ADR-0002 §15, ADR-0003 §2).
- Required: Ziehen statt Schieben: der Spielstand ruft `wert_lesen()` beim Bauen eines Platzes am Ereignisrand.
- Required: `laden(wert)` erst nach gelungenem Laden bzw. bei der Gründung vor `welt_angelegt`, in Anmeldereihenfolge.

---

## Acceptance Criteria

*From GDD `design/gdd/test-messung.md`, scoped to this story:*

- [ ] **AC-26** (Regel 3, Sicherung) GIVEN eine Welt, deren letzter Besuch 1 Tag zurückliegt, und ein Fake-Speicher, der beim Verstecken nicht schreibt, WHEN die App geöffnet, nach 30 s sichtbarer Zeit ohne Eingriff geschlossen und danach neu geladen wird, THEN enthält die Messung den Besuchssatz dieses Besuchs.
- [ ] **AC-27** (Regel 3, Auslöser) GIVEN ein leerer Speicher, WHEN der Spieler eine neue Welt anlegt und der Kern nach Live geht, THEN steht genau ein Besuchssatz, und `start_utc_s` ist gesetzt. GIVEN ein Importblock, dessen `zuletzt_aktiv` weniger als `besuch_pause_s` zurückliegt, WHEN er geladen ist, THEN kommt genau ein Besuchssatz dazu. GIVEN ein Importblock, nach dem der Kern beim Laden ein Öffnen meldet, THEN kommt ebenfalls genau ein Besuchssatz dazu, nicht zwei.

---

## Implementation Notes

*Derived from ADR-0005 §7, ADR-0002 §15/§16 and ADR-0003 §2:*

- Host setzt `eingaben.messung_quelle` (Platz besteht in `src/host/host.gd`) und meldet sie über den bestehenden Weg an; Verdrahtung in `src/host/host_systeme.gd` oder dem Aufbau, der die anderen Eigenabschnitte baut.
- Auslöser: Öffnen des Kerns; Live nach bestätigter neuer Welt (Satz erst nach `laden(neue_welt_wert())`); geladener Import ohne Öffnen. Je Laden oder Weltstart höchstens ein Satz (Merker im Laufzustand des Hosts, nicht im Abschnitt).
- Der Satz hängt vor dem Sicherungspunkt am Ende des Nachholens (Spielstand Regel 7) an, damit der nächste Platz ihn trägt.
- Headless-Aufbau (`EchterKernAufbau`) für den Integrationstest nutzen; Fake-Speicher, der beim Verstecken nicht schreibt.

---

## Out of Scope

- Story 008: Weltwechsel im Kopf, Import-Ersetzen, Absturz, alter Stand.

---

## Files

- `src/host/host.gd`, `src/host/host_systeme.gd` (andere Sessions ändern sie gerade, vorher `git status` prüfen)
- `src/systeme/messung/messung_quelle.gd`
- `tests/integration/messung/messung_besuchsausloeser_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/messung/messung_besuchsausloeser_test.gd`

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/messung/story-003-besuchssatz-und-teststart.md`
- Unlocks: `production/epics/messung/story-008-welt-import-absturz-alter-stand.md`, `production/epics/messung/story-009-rueckwirkungsfreiheit.md`

## Completion Notes (2026-12-22)

- Baustein `src/host/host_messung.gd` (`HostMessung`): Öffnen, Live nach neuer Welt, geladener Import; höchstens ein Satz je Laden oder Weltstart. Test `tests/unit/messung/messung_host_ausloeser_test.gd` 7 Fälle grün.
- Offen: Aufrufe in `src/host/host.gd` (Quelle bauen, Wanduhr, Ladeweg, Bild-Haken, `welt_angelegt`), AC-26 und AC-27 im Integrationstest.
