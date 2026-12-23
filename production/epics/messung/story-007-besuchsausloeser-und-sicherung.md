# Story 007: Besuchsauslöser im Host und Sicherung vor dem Sicherungspunkt

> **Epic**: Test-Messung
> **Status**: In Review
> **Layer**: Feature
> **Type**: Integration
> **Estimate**: M
> **Manifest Version**: 2026-12-21
> **Last Updated**: 2026-12-23 (`vollstaendig` aus der Prognose-Ablage; In Review)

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

- [x] **AC-26** (Regel 3, Sicherung) GIVEN eine Welt, deren letzter Besuch 1 Tag zurückliegt, und ein Fake-Speicher, der beim Verstecken nicht schreibt, WHEN die App geöffnet, nach 30 s sichtbarer Zeit ohne Eingriff geschlossen und danach neu geladen wird, THEN enthält die Messung den Besuchssatz dieses Besuchs.
- [x] **AC-27** (Regel 3, Auslöser) GIVEN ein leerer Speicher, WHEN der Spieler eine neue Welt anlegt und der Kern nach Live geht, THEN steht genau ein Besuchssatz, und `start_utc_s` ist gesetzt. GIVEN ein Importblock, dessen `zuletzt_aktiv` weniger als `besuch_pause_s` zurückliegt, WHEN er geladen ist, THEN kommt genau ein Besuchssatz dazu. GIVEN ein Importblock, nach dem der Kern beim Laden ein Öffnen meldet, THEN kommt ebenfalls genau ein Besuchssatz dazu, nicht zwei.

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

**Status**: [x] Erstellt, grün

| AC | Test in `tests/integration/messung/` |
|---|---|
| AC-26 | `messung_sicherung_test.gd` |
| AC-27 Teil 1 | `messung_host_produktion_test.gd` |
| AC-27 Teile 2 und 3 | `messung_import_ausloeser_test.gd` |
| Werte des Hosts | `messung_host_werte_test.gd`, `messung_besuchsausloeser_test.gd` |

Regression am 2026-12-23 auf 41dc25a7 plus dieser Änderung und nachweis/023: `tests/unit/messung`, `tests/integration/messung` und `host_prognose_nachweis_test.gd`, 126 von 126 Fällen grün.

---

## Dependencies

- Depends on: `production/epics/messung/story-003-besuchssatz-und-teststart.md`
- Unlocks: `production/epics/messung/story-008-welt-import-absturz-alter-stand.md`, `production/epics/messung/story-009-rueckwirkungsfreiheit.md`

## Completion Notes (2026-12-22)

- Baustein `src/host/host_messung.gd` (`HostMessung`): Öffnen, Live nach neuer Welt, geladener Import; höchstens ein Satz je Laden oder Weltstart. Test `tests/unit/messung/messung_host_ausloeser_test.gd` 7 Fälle grün.
- `HostMessung.fuer_host` (decb277a): Quelle aus Klasse B, Wanduhr, Offset und Build aus `HostEingaenge`, `hub_pm` und Regionen aus der Investitionen-Lesesicht, `person` aus dem Zufall des Hosts. Die Nachweis-Lesesicht wird höchstens einmal je Wanduhrsekunde oder bei Zustandswechsel gelesen. Test `tests/integration/messung/messung_besuchsausloeser_test.gd` 3 Fälle grün.
- Host-Anschluss in `src/host/host.gd` (dfae7100): `_messung_bauen` vor `_anmelden`, Quelle im Ladeweg, `welt_angelegt` bei `ok`, `_messung_bild` nach jedem Bild und direkt nach jedem Sichtbarkeitswechsel. Damit steht der Satz eines Öffnens vor dem nächsten Bild und damit vor dem Sicherungspunkt. `tests/unit/host` 199 und `tests/integration/host` 157 Fälle grün.
- `vollstaendig` lieferte im Host zunächst fest 1; behoben am 2026-12-23, siehe unten.
- AC-27 Teil 1 über den Produktionsstart belegt: `tests/integration/messung/messung_host_produktion_test.gd` (Hauptszene, leerer `FakeAdapter`, `Host.gruendung_bestaetigen`, Live): genau ein Besuchssatz, `start_utc_s` = Wanduhr. Gegenprobe rot (Host verbindet `welt_angelegt` nicht).
- AC-26 belegt: `tests/integration/messung/messung_sicherung_test.gd` (Produktweg wie `host_laden_bis_live_test.gd`: Sitzung 1 gründet, Sitzung 2 einen Tag später holt nach bis Live und bleibt 30 Bilder sichtbar, Sitzung 3 lädt 30 s später). Der frühere Hänger in Laden kam vom Fixture-Platz mit Spielzeit 0 (Testaufbau). Der Produktweg deckte zwei Fehler im Spielstand auf, beide behoben: gesicherte Plätze trugen keine Eigenabschnitte (ADR-0002 §15, `SpeicherBruecke` zog `eigenabschnitte_ziehen` nie), und `SpeicherBruecke.klein_schreiben` lehnte ab, sodass `zuletzt_aktiv` nie im Speicher stand. Gegenprobe rot ohne den Kleinschreiber. Der Gründungsbesuch steht seit dem Nachtrag ADR-0002 §15 vom 2026-12-22 schon im Gründungsplatz: `MessungQuelle.neue_welt_wert()` hängt ihn nach dem Weltwechsel an (Werte über die Callable aus `HostMessung`), und ein Öffnen beim Übergang der neuen Welt nach Live zählt nicht. Der AC-26-Test prüft beide Sätze (T und T+1 Tag); Gegenprobe rot ohne den Satz im Gründungswert.
- AC-27 Teile 2 und 3 belegt (ADR-0002 §19, Marke `import_geladen`, spielstand/050): `tests/integration/messung/messung_import_ausloeser_test.gd`. Sitzung 1 gründet auf Speicher A; ihr Platz wird Importblock. Sitzung 2 importiert auf Speicher B über `Host.import_pruefen`/`import_ersetzen`, die Neulade-Callable kommt genau einmal. Sitzung 3 lädt L1 mit `import_geladen`. Teil 2 (`zuletzt_aktiv` 10 s zurück, kein Öffnen) und Teil 3 (ein Tag zurück, Öffnen) ergeben je genau einen Satz zum Gründungssatz. Kontrollfall ohne Import: kein neuer Satz. Gegenprobe rot ohne den L1-Aufruf im Host.

## Prüfung am Code (2026-12-23)

- **Lücke behoben:** `HostMessung.fuer_host` gab für `vollstaendig` immer 1 zurück. Jetzt kommt das Flag aus dem Ablage-Eintrag der Prognose (GDD Regel 5); ohne Prognose oder Eintrag steht 0. Der Host liest die Ablage je Aufruf, weil er sie beim Laden ersetzt. Vor der Änderung waren die Fälle „unvollständig“ und „ohne Eintrag“ rot.
- **Herkunft aller Werte im Host:** Wanduhr aus `HostUhr`; Offset und Build aus `HostEingaenge`; `hub_pm` und Regionen aus der Investitionen-Lesesicht des Spielers; `person` aus dem Zufall des Hosts; Status, Stufen, Vergleich und Abstand aus der Nachweis-Lesesicht; Käufe aus `LesesichtPort.log_lesen`; `vollstaendig` aus der Prognose-Ablage.
- **`hub_pm` ungleich 0:** Bisher prüften die Tests über den Host nur kleine Netze mit Stilmaß 0. `test_oeffnen_traegt_das_stilmass_des_netzes` prüft ein Netz mit 1000; die Gegenprobe mit festem Wert 0 ist rot.
- Sätze, die vor dieser Änderung entstanden sind, tragen weiter `vollstaendig` = 1. Eine Korrektur gibt es nicht.
- Im Browser und auf dem iPhone nicht geprüft.
