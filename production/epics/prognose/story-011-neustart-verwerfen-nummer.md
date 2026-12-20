# Story 011: Neustart, Verwerfen und Anforderungsnummer

> **Epic**: Prognose
> **Status**: Complete
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: 2026-12-19 (umgesetzt, In Review)

## Context

**GDD**: `design/gdd/prognose.md` (Regeln 2 und 10; States and Transitions „Lauf“; AC-5, AC-27, AC-28 Teil Bestätigen, Schließen, Pausiert)
**Requirement**: `TR-prognose-005`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Es gibt höchstens einen sichtbaren Lauf. Eine neue Anforderung ersetzt ihn, Schließen und Überdecken verwerfen ihn, Pausiert verwirft alle Forks. Das Weiterlaufen der Spielzeit startet keinen Lauf neu. Nach dem Bestätigen eines Kandidaten startet die Prognose den neuen Lauf mit den offenen Kandidaten selbst. Dazu gehört die Anforderungsnummer mit dem Sonderfall „doppelter Neustart“ aus ADR-0006 §2 (Gegenstück: Entscheidungs-Oberfläche Regel 15).

**ADR Governing Implementation**: ADR-0006: Prognose- und Nachweis-Pipeline (§2, „Steuerung“, „Bestätigen“, „Doppelter Neustart“, „Anforderungsnummer“)
**ADR Decision Summary**: Jede Anforderung ersetzt den laufenden oder wartenden Lauf, außer bei Anlass `&"katalog_neu"` mit gleicher gefilterter Liste wie der nach dem Bestätigen selbst gestartete Lauf. Ein einziger Zähler vergibt Anforderungsnummern, streng steigend über die Sitzung, auch über `welt_gruenden`; eine unterdrückte Anforderung gibt die Nummer des selbst gestarteten Laufs zurück.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: StringName-Anlässe (`&"oeffnen"`, `&"wahl"`, `&"zurueck"`, `&"katalog_neu"`, `&"schliessen"`, `&"ueberdeckt"`).

**Control Manifest Rules (Feature)**:
- Required: Jede Anforderung ersetzt den laufenden oder wartenden Lauf, außer im Sonderfall „doppelter Neustart“. Anforderungsnummer: ein einziger Zähler im Laufzustand, nicht in Verwaltungsdaten oder Prüfsumme; jede neu vergebene Nummer ist größer als jede frühere. Bestätigen läuft über `KommandoPort`, nicht über den Port.

---

## Acceptance Criteria

- [ ] **AC-1 Ersetzen (GDD AC-5).** Liefert bei einem Lauf in Reift eine andere Oberfläche Kandidaten, ist der alte Lauf verworfen, seine Forks sind freigegeben, und es gibt genau 1 laufenden Lauf.
- [ ] **AC-2 Kein Neustart durch Spielzeit (GDD AC-27).** Läuft bei einem Lauf in Reift die Spielzeit im Hauptverlauf um 3 600 s weiter, ohne Bestätigung und bei offener Oberfläche, startet der Lauf nicht neu, und seine Startsekunde bleibt gleich.
- [ ] **AC-3 Bestätigen, Schließen, Pausiert (GDD AC-28).** Bestätigt der Spieler bei 3 Kandidaten Kandidat 1 (Meldung `kommando_angenommen` passt nach Art, Ziel, neuem Wert und Besitzer 1), startet im nächsten Bild ein neuer Lauf mit den 2 offenen Kandidaten vom neuen Stand. `lauf_verwerfen(&"schliessen")` verwirft den Lauf, laufende Abschlüsse bleiben. Geht der Kern auf Pausiert, sind alle Forks des Laufs verworfen.
- [ ] **AC-4 Anforderungsnummer und doppelter Neustart (ADR-0006 §2).** Jede neu vergebene Nummer ist größer als jede frühere, auch über `welt_gruenden`. Der selbst gestartete Lauf nach dem Bestätigen erhält die nächste Nummer. Eine Anforderung mit Anlass `&"katalog_neu"` und gleicher gefilterter Liste wie dieser Lauf vergibt keine Nummer, startet keinen weiteren Lauf und gibt dessen Nummer zurück; mit Anlass `&"oeffnen"` und gleicher Liste ersetzt sie ihn mit neuer Nummer.

---

## Implementation Notes

- `lauf_verwerfen` vergibt keine Nummer; Neustarts ohne Anforderung (Wartet nach Live) behalten die Nummer.
- Ist nach dem Bestätigen kein Kandidat mehr offen, geht der Lauf nach Ruht, ohne neue Nummer.
- Die Meldung `kommando_angenommen` kommt aus dem Kern (ADR-0005 §7); die Prognose ist kein Fachsystem-Hook dafür. Den Anschluss im Kern so bauen wie für den Nachweis (Port-Aufruf), falls keiner existiert.

---

## Out of Scope

- Story 013: Abschluss für den angenommenen Kandidaten
- Story 014: Abschlüsse bei Pausiert

---

## Files

- `src/systeme/prognose/prognose.gd`
- `src/kern/ports/prognose_port.gd` (neu: `kommando_angenommen`, `pausiert`), `src/kern/zwischenstand_ablauf.gd` (`prognose_anbinden`, Meldung nach der Wirkung)
- `src/kern/kern.gd` (Anschluss: `prognose_anbinden` beim Bau des Ablaufs, `_prognose_pausiert()`)
- `tests/unit/prognose/prognose_neustart_nummer_test.gd` (neu, ohne Kern)
- `tests/integration/prognose/prognose_neustart_kern_test.gd` (neu, echter Kern)
- `tests/integration/prognose/prognose_huelle_fork_leser_test.gd` (drei Tests auf „höchstens ein Lauf“ umgestellt, ein Test zur Fork-Obergrenze neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/prognose/prognose_neustart_nummer_test.gd` und `tests/integration/prognose/prognose_neustart_kern_test.gd` — must exist and pass

**Status**: [x] beide Dateien bestehen

---

## Dependencies

- Depends on: `production/epics/prognose/story-010-wartet-und-rueckfall.md`
- Unlocks: `production/epics/prognose/story-013-abschluss-beim-bestaetigen.md`


## Hinweis aus Story 008

Schon umgesetzt: `lauf_anfordern` ersetzt eine noch wartende (unverarbeitete) Anforderung. Hier bleibt das Ersetzen eines laufenden Laufs (GDD Regel 2, ADR-0006 §2).

---

## Completion Notes

- Prognose: `lauf_anfordern` filtert zuerst, unterdrückt `&"katalog_neu"` mit gleicher gefilterter Liste wie der selbst gestartete Lauf (gibt dessen Nummer zurück) und ersetzt sonst Lauf und wartende Anforderung. `kommando_angenommen(kommando)` gleicht gegen die Kandidaten ab (Art, Besitzer 1, alle `nutzdaten` des Kandidaten gleich), vergibt die nächste Nummer und reiht die offenen Kandidaten ein; ohne offene Kandidaten Ruht ohne neue Nummer. `pausiert()` verwirft die Läufe (eine wartende Anforderung bleibt).
- Anschluss: `ZwischenstandAblauf.prognose_anbinden(Callable)` meldet jedes gewirkte Spielerkommando (im Haken nach der Wirkung) per Kopie an `PrognosePort.kommando_angenommen`.
- Kern-Anschluss: `Kern` bindet `prognose_anbinden` beim Bau des Ablaufs und ruft `prognose.pausiert()` in `sichtbarkeit_setzen` (nach `verstecken()`), in `_auf_woanders`, `_woanders_sperren` und als Auffangnetz in `bild()` bei Zustand Pausiert (deckt „Sichern hängt“ der Frist). Der Test für Pausiert läuft über `sichtbarkeit_setzen(false)`.
- Story 013 baut den Abschluss aus den Forks des Laufs; `kommando_angenommen` verwirft den Lauf heute sofort. Story 013 muss die Forks vorher übernehmen.
- Lauf ersetzen: Auch eine Anforderung ohne Kandidaten nach dem Filtern verwirft Lauf und wartende Anforderung (die Oberfläche zeigt eine andere Lage).
- Verdrängung älterer Läufe: Durch GDD Regel 2 (höchstens ein Lauf) entfällt sie. Die Schleife in `anforderungen_verarbeiten` bleibt als Sicherheitsnetz für die Obergrenze `LAUF_FORKS_MAX` (ADR-0006 §4); die Obergrenze belegt `test_mehr_kandidaten_als_erlaubt_bleiben_unter_der_fork_obergrenze`.
- Review-Behebungen: Die Quelle des Kerns ist eine Methoden-Callable statt eines Lambdas (kein Zyklus Kern, Zwischenstand; `test_freigegebener_kern_bleibt_nicht_ueber_den_zwischenstand_am_leben` schlägt mit dem Lambda fehl). Die Anforderung räumt alte Läufe auch ohne verdrahtete Messung (`test_anforderung_ohne_verdrahtete_messung_raeumt_den_alten_lauf`). Das Auffangnetz in `bild()` belegt `test_pausiert_ueber_sichern_haengt_verwirft_die_laeufe_im_naechsten_bild`.
- Entscheidungen des Koordinators: Pausiert bei `_auf_woanders` und `_woanders_sperren` mit `sichern_haengt` bleibt. `&"katalog_neu"` wird auch bei einem fertigen selbst gestarteten Lauf mit gleicher Liste unterdrückt (ADR-0006 §2, Ausnahme). `PrognosePort.kommando_angenommen` ist eine Benachrichtigung; das Routing des Kommandos bleibt beim `KommandoPort`.
- Abschluss (Koordinator, 2026-12-20): Unabhängiges Review APPROVE mit ADVISORY-Befunden (RefCounted-Zyklus über das Lambda, Räumen vor der Messungsprüfung, Auffangnetz ohne Test, Obergrenze nicht mehr belegt); alle behoben. Volle Suite vor dem Commit grün: 4100 Fälle, 0 Fehler, 0 Failures.
