# Story 001: `PlattformPort`, `PlattformLage`, Desktop-Variante, `FestePlattform` und `Host.plattform()`

> **Epic**: Web-Plattform
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: M (etwa 1 Tag)
> **Manifest Version**: 2026-12-19
> **Last Updated**: 2026-12-20 (umgesetzt, In Review)

## Context

**GDD**: kein eigenes GDD; abnehmend `design/gdd/reederei-identitaet.md` (Namensfeld) und `design/gdd/entscheidungs-oberflaeche.md` (EO Regel 13)
**Requirement**: Untraced — der Port hat keine eigene TR-ID; er trägt TR-identitaet-005, TR-identitaet-009, TR-oberflaeche-009 und TR-einstieg-010 (siehe EPIC.md)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Diese Story legt die Schnittstelle an, über die jedes Browser-Wissen in das Spiel kommt. Sie baut noch keinen Browser-Teil. Sie liefert den abstrakten Port, das unveränderliche Wertobjekt, eine Desktop-Variante mit neutralen Werten für Editor und Nicht-Web-Builds und die Fake-Klasse `FestePlattform` für headless Tests. Der Host bietet den Port der Darstellung als Dienst `Host.plattform()` an. Damit lässt sich identitaet/014 schon gegen den Fake bauen und testen, bevor der Web-Adapter steht.

**ADR Governing Implementation**: ADR-0009 §2 und Key Interfaces; ADR-0003 (Host als einziger Plattformort, Host-Dienste, `Host.Eingaben`); ADR-0008 §3 (Fakes)
**ADR Decision Summary**: `PlattformPort` (`@abstract`, `extends RefCounted`) liefert eine unveränderliche `PlattformLage` und hat die Signale `lage_geaendert`, `zurueck_geste`, `texteingabe_geaendert` sowie die Methoden aus Key Interfaces. `FestePlattform` (in `tests/`) liefert feste Werte; auf Nicht-Web-Plattformen nutzt der Host eine Desktop-Variante. Die Darstellung erreicht die Lage nur über `Host.plattform()`.
**ADR Version**: 2026-12-14 (ADR-0009); 2026-12-14 (ADR-0003); 2026-12-07 (ADR-0008)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: `@abstract` (Godot 4.5) ist im Projekt schon im Einsatz (`Fachsystem`, ADR-0005). Eine Unterklasse muss jede abstrakte Methode implementieren, sonst lässt sie sich nicht instanziieren. Kein Browser-Verhalten in dieser Story.

**Control Manifest Rules (Foundation)**:
- Required: Fakes liegen in `tests/support/fakes/` und sind konkrete Unterklassen der Port-Basisklassen; jeder Fake ist selbst getestet (ADR-0008 §3).
- Required: Plattformzugriff (`Time`, `OS`, `Engine`, `JavaScriptBridge`) nur im Host und im Spielstand-Adapter (Global Rules, Cross-Cutting Constraints).
- Forbidden (Presentation): Die Darstellung nutzt nie Kern-Interna, den Spielstand-Adapter oder `JavaScriptBridge` direkt.

---

## Acceptance Criteria

- [ ] **AC-1 Port und Lage.** `src/host/plattform_port.gd` definiert `PlattformPort` (`@abstract`, `class_name`, `extends RefCounted`) mit genau den Signalen und Methoden aus ADR-0009 Key Interfaces, einschließlich der Typen (`texteingabe_oeffnen(art: StringName, vorgabe: String, rechteck: Rect2) -> void` usw.). `src/host/plattform_lage.gd` definiert `PlattformLage` (`RefCounted`) mit den Feldern aus §2: `safe_o`, `safe_u`, `safe_l`, `safe_r`, `tastatur_hoehe` (Godot-Bildeinheiten), `querformat`, `ist_ios`, `ist_app`, `reduzierte_bewegung_system`, `schrift_faktor_pm` (int), `schrift_system_lesbar`, `ansage_ueber_host`. Die Felder werden nur beim Bau gesetzt und sind danach nur lesbar; ein Test belegt, dass es keinen öffentlichen Setter gibt und dass eine neue Lage ein neues Objekt ist.
- [ ] **AC-2 Desktop-Variante.** `DesktopPlattform` (`src/host/desktop_plattform.gd`) implementiert jede Methode des Ports und liefert die Werte aus §2: Safe Area 0, `tastatur_hoehe` 0, `ist_ios` und `ist_app` falsch, `reduzierte_bewegung_system` falsch, `schrift_faktor_pm` 1000, `schrift_system_lesbar` falsch, `ansage_ueber_host` falsch, `querformat` falsch. `geraet_lesen` liefert `""`, `geraet_schreiben` liefert `false`. `texteingabe_oeffnen`, `texteingabe_setzen`, `texteingabe_schliessen` und `live_ansage` haben keine Wirkung und senden kein Signal. Diese neutralen Werte gelten bis zu den späteren Stories für §3 bis §8, §10 und §12, die noch nicht angelegt sind.
- [ ] **AC-3 `FestePlattform`.** `tests/support/fakes/feste_plattform.gd` ist eine konkrete Unterklasse von `PlattformPort`. Ein Test kann die Lage beim Bau und mit `lage_setzen(lage)` vorgeben (sendet `lage_geaendert` genau einmal), Texteingaben mit `eingabe_einspeisen(text)` und die Zurück-Geste mit `zurueck_einspeisen()` einspeisen und die Aufrufe von `texteingabe_oeffnen` (mit `art`, `vorgabe`, `rechteck`), `texteingabe_setzen` und `texteingabe_schliessen` in Reihenfolge auslesen. Der Fake hat einen eigenen Test.
- [ ] **AC-4 Host-Dienst.** `Host.Eingaben` bekommt das Feld `plattform: PlattformPort` (Standard `null`). Der Host setzt bei `null` eine `DesktopPlattform` ein (die Wahl von `WebPlattform` im Web-Build folgt in Story 003) und gibt über `Host.plattform()` während der ganzen Laufzeit dieselbe Instanz zurück. Ein Integrationstest mit `FestePlattform` belegt, dass `Host.plattform()` den injizierten Port liefert. Ein Architektur-Scan belegt, dass keine Datei unter `src/anzeige/` `JavaScriptBridge` nennt.

---

## Implementation Notes

- Die genaue Signatur von `PlattformLage` legt diese Story fest (ADR-0009 Key Interfaces: „Die genaue Signatur legt die Story fest; Einheiten und Felder sind hier verbindlich“). Empfohlen: Bau über `_init` mit benannten Werten oder eine statische Fabrik; Felder als Getter-Properties ohne Setter.
- Die Injektion folgt dem bestehenden Muster in `src/host/host.gd` (`class Eingaben`, Felder wie `ist_ios_quelle`). `HostIos.erkennen` (einstieg/008) bleibt in dieser Story unverändert; die Ablösung durch `PlattformLage.ist_ios` gehört zu §6 und ist noch ohne Story.
- Kein `Node`: Port und Lage sind `RefCounted`, damit sie headless und im Golden-Run ohne Szene laufen.
- Testdateien nach ADR-0008 §2: Testwurzel plus Epic-Name, Dateien `<system>_<feature>_test.gd`.

---

## Out of Scope

- Story 002: HTML-Shell und `otdPlattform`.
- Story 003: `WebPlattform`, Texteingabe, `tastatur_hoehe`, Wahl des Adapters im Web-Build.
- Story 004: Schriftfaktor.
- ADR-0009 §3 bis §8, §10, §12 (Gesten, Safe Area, Zurück, iOS/App, reduzierte Bewegung, Geräte-Speicher, AccessKit, Querformat): noch ohne Story.

---

## Files

- `src/host/plattform_port.gd` (neu)
- `src/host/plattform_lage.gd` (neu)
- `src/host/desktop_plattform.gd` (neu)
- `src/host/host.gd` (`Eingaben.plattform`, `Host.plattform()`)
- `tests/support/fakes/feste_plattform.gd` (neu)
- `tests/unit/web_plattform/plattform_lage_test.gd` (neu)
- `tests/unit/web_plattform/plattform_desktop_test.gd` (neu)
- `tests/unit/web_plattform/plattform_feste_plattform_test.gd` (neu)
- `tests/integration/web_plattform/plattform_host_dienst_test.gd` (neu, mit Architektur-Scan)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Unit: `tests/unit/web_plattform/plattform_lage_test.gd`, `plattform_desktop_test.gd`, `plattform_feste_plattform_test.gd` — müssen existieren und grün sein
- Integration: `tests/integration/web_plattform/plattform_host_dienst_test.gd` — muss existieren und grün sein

**Status**: [x] Angelegt und grün (Einzelläufe der vier Testdateien und der Suiten host und einstieg; Fälle: Lage 9, Desktop 5, Fake 7, Host-Dienst 9)

---

## Dependencies

- Depends on: None
- Unlocks: `production/epics/web-plattform/story-003-webplattform-texteingabe-und-tastaturhoehe.md`, `production/epics/identitaet/story-014-namensfeld-mit-bildschirmtastatur.md`

---

## Completion Notes

- `PlattformLage`: `_init(werte: Dictionary = {})`, Getter-Properties ohne öffentlichen Setter über ein privates, nie herausgegebenes Dictionary (unveränderlich per Konvention; Godot hat für RefCounted keinen echten Schreibschutz), `mit(aenderungen)` liefert ein neues Objekt, `gleich(andere)`. Längen als `float`; `schrift_faktor_pm` wird auf 1000 bis 2000 begrenzt, negative Tastaturhöhe wird 0, NaN und INF werden zu 0.
- `Host.plattform()` liefert vor `starten` eine `DesktopPlattform`; `starten` übernimmt sie bei `Eingaben.plattform == null`. Ein anderer Port nach einem Dienstaufruf oder einem früheren Start scheitert mit `Host.FEHLER_PLATTFORM`; die Instanz wechselt nie (Entscheidung: Ablehnen statt null/Warnung, weil `plattform()` so nie null liefert).
- **Lücke (ADR-0009 §9 / Key Interfaces):** Der Port hat kein Signal für Bestätigen (Return) oder blur des HTML-Felds. identitaet/014 AC-3 (Schließen bei Bestätigung) braucht eines. Nicht erfunden; Entscheidung zur ADR-Ergänzung offen.
- AC-4 Architektur-Scan: keine Datei unter `src/anzeige/` nennt `JavaScriptBridge`.
- Abschluss (Koordinator, 2026-12-20): Unabhängiges Review CHANGES REQUESTED (Unveränderlichkeit nur behauptet, NaN/INF, Instanzwechsel von Host.plattform(), wirkungslose Scan-Gegenprobe); behoben. Signal für Bestätigen/Verlassen fehlt in ADR-0009, Nachtrag zur Freigabe beim Nutzer. Volle Suite vor dem Commit grün: 4100 Fälle, 0 Fehler, 0 Failures.
