# Story 021: `schiffe_bedarf` und `bedarf_vorschau`

> **Epic**: Liniennetz und Takt
> **Status**: Complete
> **Layer**: Core
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-13

## Context

**GDD**: `design/gdd/liniennetz-und-takt.md` (Formulas `schiffe_bedarf`; Vertrag: Lesesicht `bedarf_vorschau`)
**Requirement**: `TR-liniennetz-008`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

`schiffe_bedarf = max(1, (umlauf_s + takt_s − 1) / takt_s)` ist eine reine Planungsgröße für die Anzeige. Diese Story baut die Rechnung für die vier Stufen und `bedarf_vorschau(haefen)` für eine noch nicht angelegte Hafenfolge. Den Umlauf `umlauf_s` (Reisezeit je Abschnitt, `halt_s` der Bezugsklasse) liefert Schiffe und Reisen; die Formel und die Werte gehören dort hin.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§3 Lesesichten, §7 Lesewege)
**ADR Decision Summary**: Lesesichten ohne Zustand sind reine Funktionen des Snapshots ohne Wirkung auf Zähler oder Zufallsindex; ein Leser holt Werte anderer Systeme nur über deren Lesesicht oder `*Api`.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Aufrunden über die Ganzzahlformel `(a + b - 1) / b` mit positiven Operanden; kein `ceil` auf `float`.

**Control Manifest Rules (this layer)**:
- Required: Eine Lesesicht ist unveränderlich und enthält nur Werte oder tiefe Kopien
- Forbidden: `float`; Schreiben in den Zustand
- Guardrail: Die Umlaufzeit kommt über eine schmale Schnittstelle von Schiffe und Reisen, nie über eine konkrete Klasse

---

## Acceptance Criteria

*Aus `design/gdd/liniennetz-und-takt.md`, auf diese Story zugeschnitten:*

- [x] **AC-31** GIVEN `umlauf_s` und die Stufen 24 h, 12 h, 8 h, 6 h, WHEN `schiffe_bedarf` rechnet, THEN gilt: 23340 ergibt 1, 1, 1, 2; 19000 ergibt 1, 1, 1, 1; 204840 ergibt 3, 5, 8, 10; 140000 ergibt 2, 4, 5, 7; 233520 ergibt 3, 6, 9, 11; 166000 ergibt 2, 4, 6, 8; 614520 ergibt 8, 15, 22, 29.
- [x] **AC-32 (Teil Bedarf)** GIVEN `takt_s` 21600, WHEN `umlauf_s` 0, 21600, 21601 ist, THEN ist `schiffe_bedarf` 1, 1, 2.
- [x] **AC-82** GIVEN eine noch nicht angelegte Hafenfolge mit 1 Abschnitt von 670 sm, also Küstenfrachter als Bezugsklasse (`halt_s` 1920), WHEN `bedarf_vorschau` rechnet, THEN ist das Ergebnis 3, 5, 8, 10 und die Prüfsumme bleibt unverändert.

---

## Implementation Notes

*Aus der Formel der GDD:*

- `umlauf_s = 2 · Σ reise_s + 2 · (haefen − 1) · halt_s`. Die Reisezeit je Abschnitt (`reise_s`) und `halt_s` liefert ein Port `UmlaufQuelle` von Schiffe und Reisen mit der Methode `umlauf_s(haefen, bezugsklasse)`; dieses Epic definiert nur den Port und nutzt in Tests einen Fake mit den Werten der GDD.
- Bezugsklasse: die Klasse mit den meisten zugeteilten Schiffen der Linie, bei Gleichstand die mit der kleineren `geschwindigkeit`; ohne Schiffe der Küstenfrachter. Auch diese Wahl gehört Schiffe und Reisen; hier wird nur das Ergebnis des Ports verwendet.
- `schiffe_bedarf_je_stufe` liefert vier Werte in der Reihenfolge von `takt_stufen_s`.
- **Nicht in dieser Story:** AC-4 und der Teil „`reise_s` 67000, `umlauf_s` 140000“ von AC-32. Die Formel `reise_s` gehört Schiffe und Reisen und wird in dessen Epic abgenommen (siehe offene Punkte des Berichts).

---

## Out of Scope

- Epic `schiffe`: `reise_s`, `halt_s`, Bezugsklasse, AC-4
- Story 022: Aufnahme von `schiffe_bedarf` in die Lesesicht

---

## Files

- `src/systeme/liniennetz/lesesicht/schiffe_bedarf.gd`
- `src/systeme/liniennetz/api/umlauf_quelle.gd`
- `tests/unit/liniennetz/liniennetz_schiffe_bedarf_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/liniennetz/liniennetz_schiffe_bedarf_test.gd` — must exist and pass

**Status**: [x] `tests/unit/liniennetz/liniennetz_schiffe_bedarf_test.gd` besteht (6 Tests, Suite 1388/1388, Exit 0)

---

## Dependencies

- Depends on: `production/epics/liniennetz/story-002-taktstufen-und-planungsformeln.md`
- Unlocks: `production/epics/liniennetz/story-022-lesesicht-je-linie.md`

---

## Completion Notes

**Abgeschlossen**: 2026-12-13 | **Review**: Kernphasen als Selbstprüfung (Typisierung, Doc-Kommentare, kein `float`, keine Engine-Wörter, Lesesicht ohne Schreiben) | **Urteil**: COMPLETE

- Dateien: `src/systeme/liniennetz/api/umlauf_quelle.gd` (abstrakter Port), `src/systeme/liniennetz/lesesicht/schiffe_bedarf.gd`, Test `tests/unit/liniennetz/liniennetz_schiffe_bedarf_test.gd`.
- AC-31 `test_ac31_bedarf_je_stufe`; AC-32 (Bedarf) `test_ac32_grenzen_des_aufrundens`; AC-82 `test_ac82_vorschau_kuestenfrachter` (Aufrufe des Fakes, Eingabe und Zustand unverändert).
- Entscheidungen: Port `UmlaufQuelle.umlauf_s(haefen: Array[int], bezugsklasse: int) -> int`, Fehlerwert `KEINE` (-1); `OHNE_KLASSE` (0) heißt "keine Klasse angegeben", die Umsetzung nimmt dann den Küstenfrachter (schiffe/035 muss das beachten; `Bezugsklasse.KEINE` ist ebenfalls 0). Fehler der Vorschau und von `schiffe_bedarf_je_stufe` bei negativem Umlauf: leeres `Array[int]`; `bedarf` statisch mit `KEINE`.
- Der Architektur-Scan-Test (`simulationskern_architektur_scan_test.gd`) prüft nur Quelltext-Regeln, keine Klassennamen anderer Systeme; er musste nicht geändert werden. ADR-0005 §8 führt `UmlaufQuelle` seit dem Nachtrag 2026-12-12 (vom Nutzer freigegeben) in der Matrix; ein weiterer Nachtrag entfiel.
- Offen: Aufnahme in die Lesesicht (Story 022); Umsetzung des Ports (schiffe/035).

**Unabhängiges Review 2026-12-13 (lead-programmer): APPROVED WITH SUGGESTIONS, COMPLETE WITH NOTES.**
- Ganzzahlformel, kein `float`, keine Schreibzugriffe; Port in der Matrix (`liniennetz>schiffe>UmlaufQuelle`); Eingabe wird dupliziert (Test belegt).
- Advisory: AC-82 „Prüfsumme bleibt unverändert“ ist nur über Linienfelder und Zustandsanzahl belegt, nicht über die Kern-Prüfsumme; Nachweis mit Story 022 am Kern.
- Hinweis für Story 022: `SchiffeBedarf` nimmt den Port per Konstruktor. `Liniennetz` selbst muss `UmlaufQuelle` in `apis_verdrahten` über das `ApiRegister` holen (ADR-0005 §1) und weiterreichen; `Liniennetz` hat den Hook noch nicht.
- Advisory: `OHNE_KLASSE` (0) und `Bezugsklasse.KEINE` (0) fallen zusammen; schiffe/035 muss das beachten (steht in den Notes).
