# Story 008: Zustandsabschnitt `schiffe` schreiben, lesen und kopieren

> **Epic**: Schiffe und Reisen
> **Status**: Complete
> **Layer**: Core
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-14

## Context

**GDD**: `design/gdd/schiffe-und-reisen.md` (Vertrag mit dem Simulationskern: Zustandsschlüssel; AC-45)
**Requirement**: `TR-schiffe-005`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Der gesamte Zustand liegt unter dem Schlüssel `schiffe`, Version 1: die Schiffe aufsteigend nach `quelle`, ihre Posten, die Reisezähler und der Zähler `wartezeit_kai_s` je Besitzer. Derselbe Code schreibt in Prüfsumme und Wertbaum. `kopieren()` liefert den Zustand für einen Fork.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§2); ADR-0002: Spielstand und Speicher-Port (Abschnitte, §8)
**ADR Decision Summary**: Jedes System schreibt seine Felder in einer im Code dokumentierten festen Reihenfolge über den `AbschnittSchreiber`; `abschnitt_lesen` läuft auf einer Kopie, migriert Version für Version und gibt bei Scheitern `false` zurück. Ein scheiternder Abschnitt lässt das ganze Laden scheitern.
**ADR Version**: 2026-12-11 (ADR-0005), 2026-12-12 (ADR-0002)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Zustand in Packed-Arrays wird nie über einen Setter beobachtet. Tiefe Kopien mit `duplicate(true)` bei Array und Dictionary, `duplicate_deep()` bei verschachtelten `Resource`-Bäumen; ein flaches `duplicate()` ist verboten. Ob Packed-Arrays als Rückgabewert Referenz oder Kopie liefern, ist am Build 4.7.2 zu prüfen (ADR-0005, Verification Required 3).

**Control Manifest Rules (this layer)**:
- Required: Feste, im Code dokumentierte Feldreihenfolge; Stammobjekte aufsteigend nach `quelle`; `abschnitt_lesen` auf einer Kopie, `false` bei Scheitern
- Required: `kopieren()` hält die Größenordnung des Spike-Forks (442 KB, 0,56 ms)
- Forbidden: Zustand in Packed-Arrays über Setter beobachten; Abgeleitetes im Abschnitt

---

## Acceptance Criteria

*Aus `design/gdd/schiffe-und-reisen.md` (AC-45) und ADR-0005 §2:*

- [x] **AC-45 (Teil)** GIVEN ein Zustand mit mehreren Schiffen in verwürfelter Anlegefolge, WHEN der Abschnitt geschrieben wird, THEN steht er unter `schiffe`, Version 1, mit den Schiffen aufsteigend nach `quelle`, und das System hat 0 Zufallsziehungen.
- [x] GIVEN ein geschriebener Abschnitt, WHEN er auf einer Kopie gelesen und erneut geschrieben wird, THEN sind beide Schreibungen bitgleich, einschließlich Posten, Reisezähler und der drei Werte `wz_summe`, `wz_n`, `wz_t` je Besitzer.
- [x] GIVEN eine unbekannte Version oder ein abgeschnittener Abschnitt, WHEN `abschnitt_lesen` läuft, THEN gibt es `false` zurück und lässt den Zustand unverändert.
- [x] **AC-45 (Fork)** GIVEN eine Kopie aus `kopieren()`, WHEN sie verändert wird, THEN bleibt die Prüfsumme P des Hauptverlaufs unverändert.

---

## Implementation Notes

- Die Feldreihenfolge steht als Doc-Kommentar im Schreiber und ist die einzige Quelle; ein Test schreibt einen festen Zustand und vergleicht ihn mit einer Datei in `tests/fixtures/schiffe/`.
- Der Zähler `wartezeit_kai_s` liegt im selben Abschnitt: je Besitzer drei `int64`-Werte, aufsteigend nach Besitzer. Die Rechenregeln dazu liefert Story 009.
- Abgeleitetes (Caches, Lesesicht-Zwischenspeicher) gehört nicht in den Abschnitt; es wird in `nach_laden_ableiten` neu gebaut.
- Zufallsziehungen gibt es in diesem System nicht; der Test zählt Zugriffe auf den Zufallsport im Fake und erwartet 0.

---

## Out of Scope

- Story 009: Fortschreibung des Zählers `wartezeit_kai_s`
- Story 031: Speichern und Laden im Gesamtszenario
- Epic `spielstand`: Wertbaum-Kodierung, Format `LWSS`

---

## Files

- `src/systeme/schiffe/schiffe_abschnitt.gd`
- `src/systeme/schiffe/schiffe_system.gd` (Erweiterung aus Story 007)
- `tests/unit/schiffe/schiffe_abschnitt_test.gd`
- `tests/fixtures/schiffe/abschnitt_v1.bin`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/schiffe/schiffe_abschnitt_test.gd` — must exist and pass

**Status**: [x] `tests/unit/schiffe/schiffe_abschnitt_test.gd` (9 Tests, grün), Golden `tests/fixtures/schiffe/abschnitt_v1.bin`

---

## Dependencies

- Depends on: `story-005-datenmodell-schiff-posten-reise.md`, `story-007-modulhuelle-api-und-anmeldung.md`; `production/epics/simulationskern/story-008-fachsystem-basis-und-modul-registrieren.md`, `production/epics/simulationskern/story-014-pruefsumme.md` (`AbschnittSchreiber`, `AbschnittLeser`, Prüfsumme); `production/epics/spielstand/story-007-wertbaum-einbindung.md` (Wertbaum-Einbindung)
- Unlocks: `story-009-wartezeit-zaehler.md`, `story-031-determinismus-standardszenario.md`
- Vermerk 2026-12-13 (technical-director): Die Abhängigkeit auf das ganze Epic `simulationskern` ist auf die Stories eingeengt, die diese Story fachlich braucht. Grund: Schreiber und Leser liefert Kern-Story 008, die Prüfsumme Kern-Story 014. Die Epic-Kante hielt die Story bis zum Abschluss aller Kern-Stories bis 043 gesperrt.
- Vermerk 2026-12-14 (technical-director): Die Epic-Kante ist auf die Stories eingeengt, die diese Story fachlich braucht. Grund: Die Wertbaum-Einbindung liefert Spielstand-Story 007. Die Epic-Kante hielt die Story bis zum Abschluss aller Stories des Ziel-Epics gesperrt.

---

## Completion Notes

**Completed**: 2026-12-14
**Run result**: N/A — Logic-Story, nichts Sichtbares.
**Dateien**: `src/systeme/schiffe/schiffe_abschnitt.gd` (neu, hält Zustand, schreibt, liest, kopiert), `schiffe_system.gd` (Delegation, `zustand()`), Test, Golden-Datei.
**Tests**: AC-45 Teil: `test_schluessel_version_und_schiffe_aufsteigend`, `test_keine_zufallsziehung_im_system` (Quelltext-Scan, kein Zufallsport im System). Rundlauf: `test_rundlauf_ist_bitgleich`, `test_golden_datei`, `test_leerer_zustand_rundlauf`. Abweisung: `test_unbekannte_version_*`, `test_abgeschnitten_*`, `test_ueberlanger_und_ungeordneter_*`. Fork: `test_kopie_aendern_laesst_original_bitgleich` (prüft die kodierten Bytes, aus denen P entsteht, nicht den Kern-P).
**Eigene Entscheidungen**: Feldreihenfolge im Klassenkommentar von `SchiffeAbschnitt`; `klasse` als Text; Zähler `wz_*` als Unterklasse `WartezeitZaehler` (Story 009 schreibt die Rechenregeln); Lesen prüft Bereiche, aufsteigende `quelle`/`besitzer`, Zustand 0..5, `reisezaehler` bis 2^32−1; keine Prüfung, dass `besitzer` zur `quelle` passt. Golden-Datei aus dem eigenen Code erzeugt (pinnt das Format, belegt es nicht unabhängig).
**Review-Hinweise (ADVISORY)**: `_schiff_lesen` über 40 Zeilen; Besitzer-Konsistenz zur `quelle` offen.
**Offen**: Schreiben in Prüfsumme über den echten Kern (AC-45 Gesamtszenario) gehört zu Story 031.

### Review Sprint 16
- `_schiff_lesen` zerlegt (`_posten_lesen`, `_aufzaehlungen_gueltig`, `_schiff_gueltig`). `lesen()` prüft jetzt `Kennungen.besitzer_von(quelle) == besitzer` und keine negativen `linie`, `hafen`, `abschnitt`, `planungsnummer`, `posten.kennung`, `menge_teu`, `ausstieg_hafen`. Ausnahme: `t_start`, `t_ankunft`, `t_abfahrt` dürfen `Linie.KEINE` (−1) tragen, `linie` 0 heißt unzugeteilt; der Doc-Kommentar nennt das.
- `ZUSTAENDE = 6` entfällt; die Prüfung nutzt `SchiffZustand.Wert.values()` und folgt dem Enum.
- Tests: `test_felder_wertebereich_lehnt_je_feld_ab` (ein Fall je Feld), `test_keine_werte_bleiben_erlaubt`. Die Entscheidung „keine Prüfung Besitzer zur `quelle`“ oben ist damit überholt.
