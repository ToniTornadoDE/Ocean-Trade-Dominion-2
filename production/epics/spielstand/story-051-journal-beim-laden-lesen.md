# Story 051: Journal beim Laden lesen und bestätigte Kommandos wiedergeben

> **Epic**: Spielstand
> **Status**: In Review
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: M (etwa 1 Tag)
> **Manifest Version**: 2026-12-19
> **Last Updated**: 2026-12-23

## Context

**GDD**: `design/gdd/spielstand.md` (Regeln 7, 9 und 15, Formel `log_beginn`, AC-18), `design/gdd/simulationskern.md` (Regel 26, AC-61, AC-71)
**Requirement**: `TR-spielstand-???` (Journal im echten Ladeweg)

`JournalLeser` hatte in `src/` keinen Aufrufer. Ein bestätigtes Kommando ging deshalb verloren, wenn die Seite vor der nächsten Platzsicherung neu lud. Der Kern schrieb außerdem ein `log_ende` ohne die Kommandos aus Live; mit gelesenem Journal hätte ein im Platz enthaltenes Kommando doppelt gewirkt. Beides gehört deshalb in eine Änderung.

**ADR Governing Implementation**: ADR-0002: Spielstand und Speicher-Port (§9 Schritte 6 und 11, §13)
**ADR Decision Summary**: Nach Platzwahl und Migration liest der Spielstand den Store `journal`, wählt ab `log_ende` und `journal_basis` je Log-Index die höchste Generation und schneidet am ersten beschädigten Eintrag ab. Die Einträge wirken erst in Schritt 11.

**Engine**: Godot 4.7.2 | **Risk**: MEDIUM

---

## Acceptance Criteria

- [x] **AC-1** Ein bestätigtes Kommando wirkt nach dem Neuladen, auch wenn seither kein Platz geschrieben wurde.
- [x] **AC-2** Ein Kommando, das der gewählte Platz schon enthält, wirkt nicht ein zweites Mal. Das gilt auch beim Verstecken in der Sekunde des Kommandos und für einen Platz, der im Nachholen vor dem Eintrag entstand.
- [x] **AC-3** Kommandos der KI stehen nicht im Journal. Die Lücke, die sie im Log-Index lassen, beendet die Wiedergabe nicht.
- [x] **AC-4** Das Journal wird nur bei gewähltem Platz und nach gelungener Migration gelesen. Ein leeres Journal ergibt keine Einträge; scheitert das Lesen, endet das Laden mit `LESEN_GESCHEITERT` und nicht mit einem leeren Journal.
- [x] **AC-5** Am ersten beschädigten Eintrag endet die Auswahl. Ein beschädigter Eintrag vor `log_ende` oder unter `journal_basis` stört nicht. Der Rest hinter einer Schnittstelle kommt nach einem neuen Eintrag nicht zurück, auch nicht im Export.
- [x] **AC-6** Die Marken `ersetzen_offen` und `import_geladen` sind keine Einträge; `zwischenstand_hier` kommt unverändert an. Einträge der alten Welt gelten nach einem abgebrochenen Ersetzen nicht, Einträge eines Imports gelten.
- [x] **AC-7** Nach Neuladen, Verstecken und Zeigen sowie mehrfachem Verstecken im Nachholen gleicht der Zustand Abschnitt für Abschnitt der Prüfsumme des durchgehenden Laufs, mit KI-Kommandos zwischen zwei Käufen.
- [x] **AC-8** Fehlt ein Spieler-Eintrag, endet die Wiedergabe dort. Er gilt nicht als Lücke der KI, solange die KI den Log-Index nicht zufällig genau füllt (siehe Offen).

---

## Test Evidence

| AC | Test |
|---|---|
| AC-1 bis AC-3, AC-7, AC-8 | `tests/integration/host/host_journal_laden_test.gd` (14 Fälle, Hauptszene mit `FakeAdapter`) |
| AC-4 bis AC-6 | `tests/integration/spielstand/spielstand_journal_laden_test.gd` (13 Fälle), `spielstand_export_test.gd` (Rest hinter der Schnittstelle) |
| Web | `production/qa/evidence/spielstand-051-journal-laden/evidence.md` |

---

## Files

- `src/spielstand/lade_pipeline.gd`, `src/spielstand/journal_leser.gd`, `src/spielstand/spielstand.gd`, `src/spielstand/export.gd`
- `src/kern/kern.gd` (`_nachhol_sichern`, `_schlange_fuer_laden`), `src/kern/zwischenstand_ablauf.gd` (`wiedergeben`)

---

## Completion Notes (Stand 2026-12-22)

- Rot vor der Änderung: Das Kommando fehlte nach dem Neuladen. Nur mit dem Leseweg wirkte es nach einer Platzsicherung doppelt. Ohne die Änderung in `wiedergeben` scheitert der Fall mit dem KI-Kommando.
- Nachbesserung nach 6277adc4: Entstand ein Platz im Nachholen, während ein Eintrag hinter einem Kommando der KI noch wartete, zählte `log_ende` das KI-Kommando nicht mit. Beim nächsten Laden blieb die Lücke, und der wartende Kauf ging verloren. `log_ende` endet jetzt vor dem ersten offenen Eintrag. Vorher rot: `test_platz_im_nachholen_nach_einer_ki_luecke_verliert_und_verdoppelt_nichts`.
- `log` und `log_ende` sind im echten Ladeweg gefüllt (Story 046). `log_ende` war für Kommandos aus Live zu klein; story-046 AC-2 verlangte das und widersprach GDD Regel 9 und AC-18. Der Test ist berichtigt.
- `simulationskern_laden_fenster_test.gd` setzte `eingriff_anfordern` als Wahrheitswert. Der Platz ließ sich damit nicht kodieren; das Produkt sendet die Ganzzahl 1.

## Offen

- Der Fehlerzähler ist in AC-7 in beiden Läufen gleich, aber nicht 0: `Kern.ereignisse_je_sekunde_setzen` hat in `src/` keinen Aufrufer. Der Kern rechnet deshalb mit höchstens einem Ereignis je Sekunde statt 7 000 und verschiebt die übrigen. Mit 7 000 (Gegenprobe in einer Kopie) ist der Zähler in allen Läufen 0.
- Ein Journal-Eintrag trägt keine Nummer unter den Spieler-Kommandos. Erzeugte die KI nach einem fehlenden Spieler-Eintrag genau so viele Kommandos mehr, wie Einträge fehlen, bliebe das unbemerkt.
- Fällt der Kern während des Rückkehr-Laufs aus Live nach Nachholen, warten Kern und Zeitraffer aufeinander, bis jemand tippt. Der Test beendet den Lauf deshalb mit einem Tipp.
- Kern AC-61 verlangt, dass die abgeschnittenen Einträge gelöscht werden. Der `SpeicherAdapter` hat dafür keine Operation (ADR-0002 Key Interfaces). Bis dahin hält die Generationsregel den Rest vom Laden und vom Export fern.
- `SpeicherBruecke.journal_kuerzen` warnt bei jedem Aufruf des Kerns, obwohl das Journal selbst kürzt.
- iPhone: nicht gemessen.

- Nachprüfung 2026-12-23: `tests/unit` und `tests/integration` von spielstand, simulationskern und host liefen zusammen grün (2375 Fälle mit karte-Integration und zwei Einzelsuiten; 5 Prüfungen der Build-Kennung brauchen ein Git-Repository und liefen einzeln grün). Status „In Review“; iPhone nicht gemessen.
