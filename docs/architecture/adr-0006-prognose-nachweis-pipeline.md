# ADR-0006: Prognose- und Nachweis-Pipeline (Forks und Kontrollverläufe)

## Status

Proposed

> **Bleibt Proposed bis Prüfpunkt A.** Gemessen werden dort die D5-Rechenzeit (Kontrollverläufe je 48 h) und die Prognose-Laufzeit (S2-b); die Liste steht in `production/estimates/pruefpunkt-a-messliste.md` (Commit ed9fe58) und wird hier nicht kopiert.
>
> **Wer Accepted setzen darf:** der Nutzer, oder `technical-director` auf ausdrückliche Bestätigung des Nutzers.

## Date

2026-11-23

## Last Verified

2026-11-23

## Decision Makers

Nutzer (S1-c Option A, 2026-11-23); Architektur-Entwurf in der Session `/create-architecture`. TD-ARCHITECTURE und LP-FEASIBILITY im Lean-Modus übersprungen.

## Summary

Prognose und Nachweis rechnen mit Kopien des Kernzustands. Sie konkurrieren im Single-Thread-Web um dasselbe Bildbudget wie der Hauptverlauf, und ihre Aufträge müssen Neuladen, Pausieren und Regeldaten-Wechsel überstehen oder sauber enden. Entschieden wird: Beide sind „Rechner“ hinter einer gemeinsamen Schnittstelle, die der Kern-Planer nach der Rangfolge aus ADR-0001 bedient. Prognose-Forks leben nur im Speicher. Kontrollaufträge des Nachweises liegen mit Zwischenstand in den Verwaltungsdaten und rechnen nacheinander, das älteste Fenster zuerst.

## Engine Compatibility

| Field | Value |
|-------|-------|
| **Engine** | Godot 4.7.2 (Web-Export, Single-Thread) |
| **Domain** | Core |
| **Layer** | Feature |
| **Knowledge Risk** | HIGH (GDScript 4.5–4.7) |
| **References Consulted** | `docs/engine-reference/godot/breaking-changes.md`, `current-best-practices.md`; Spike 2 (`prototypes/simulationskern-spike2-2026-11-09/`) |
| **Post-Cutoff APIs Used** | `@abstract` (4.5) für `Rechner` |
| **Verification Required** | Rechenzeiten an Prüfpunkt A; bitgleiche Kontrollverläufe Chrome/Safari |

## ADR Dependencies

| Field | Value |
|-------|-------|
| **Depends On** | ADR-0001 (Kern: Fork, Rangfolge, Nachweis-Vorlauf), ADR-0002 (Verwaltungsdaten im Spielstand) |
| **Enables** | ADR-0007 (Anzeige von Prognose und Nachweis) |
| **Blocks** | Epics Prognose und Nachweis |
| **Ordering Note** | ADR-0004 muss die Querprüfung `abschluesse_max` ≥ `eingriffe_nachweis_max` enthalten. |

## Context

### Problem Statement

- **Prognose:** Ein Lauf hat bis zu 4 Forks (Prognose Regel 3), dazu bis zu `abschluesse_max` 3 Abschlüsse mit je 2 Forks (Regel 12).
- **Nachweis:** Je Fenster laufen bis zu 6 Kontrollverläufe (Kern Regel 18), bei bis zu `zwischenstand_max` 2 offenen Fenstern.
- **Offene Schnittstelle:** Die Rechenreihenfolge ist offen (Prognose OQ 8, fällig in `/create-architecture`).
- **S1-c:** Fällige Kontrollverläufe sollen beim Öffnen fertig sein (Nachweis Z.250, AC-55; Entscheidung in ADR-0001).

### Constraints

- Ein Thread; die Zeitbudgets setzt ADR-0001.
- Der Nachweis zeigt nur echte Differenzen (Kern Regel 19); geschätzt wird nie.
- Die Prognose schreibt nie in Log, Journal oder Ereignisstrom (Prognose Regel 15).

### Requirements

- Prognose: erste Anzeige unter `prognose_erstanzeige_us` 100 000 µs ohne laufende Abschlüsse (AC-47). Abschlüsse rechnen vor dem sichtbaren Lauf (Prognose Regel 11).
- Nachweis: Die Ergebnisse eines Fensters erscheinen gemeinsam (Nachweis Regel 7). „Nicht ermittelt“ hat fünf Gründe (Nachweis Regel 12).
- Ein Kontrollverlauf überlebt das Verstecken mit seinem Fortschritt. Nach dem Schließen startet er neu ab dem Zwischenstand, höchstens `kontroll_versuche_max` Mal.

## Decision

### 1. Gemeinsame Schnittstelle „Rechner“

```gdscript
@abstract class_name Rechner extends RefCounted
@abstract func schritt(budget_us: int) -> int     # rechnet bis zum Ereignisrand nach budget_us, liefert verbrauchte µs
@abstract func fertig() -> bool
@abstract func klasse() -> StringName              # &"prognose_abschluss", &"prognose_lauf", &"kontrolle"
func verwerfen() -> void: pass
```

Der Planer im Kern (ADR-0001, Entscheidung 3) hält die Rechner in drei Listen und verteilt je Bild:

1. Hauptverlauf.
2. Nachweis-Vorlauf: Kontrollrechner fälliger Fenster, nur im Zustand Nachholen, mit `vorlauf_anteil` und gedeckelt durch `nachweis_vorlauf_us`.
3. Prognose:
   - zuerst Abschlüsse, der älteste zuerst (Prognose Regel 11);
   - danach der sichtbare Lauf;
   - ab der Erstanzeige teilt sie das Budget mit den Kontrollverläufen (`kontroll_anteil_min`).
4. Kontrollverläufe: der Rest.

Damit ist Prognose OQ 8 beantwortet.

### 2. Prognose

- Ein Lauf legt n + 1 Forks an. Ein Lauf-Rechner rechnet sie reihum Messpunkt für Messpunkt, damit alle Kandidaten gleichzeitig die nächste Stufe erreichen. Ergebnisse gehen in die Ablage `prognose` (Verwaltungsdaten, Prognose Regel 13).
- Beim Bestätigen werden aus dem Lauf der Kandidaten- und der Basis-Fork zum Abschluss-Rechner. Die übrigen Forks fallen weg.
- **Verwerfen:** Wechselt der Kern nach Pausiert oder wegen Rückstand von Live nach Nachholen, verwirft er Lauf und Abschlüsse. Abschlüsse werden in der Ablage als „unvollständig“ markiert (Prognose Regel 10 und 15, ADR-0001 W7).
- Forks werden nie gespeichert. Nach dem Laden gibt es nur die Ablage.

### 3. Nachweis und Kontrollaufträge

**Zwischenstand.** Vor dem ersten Eingriff eines Besuchs serialisiert der Kern den Zustand als Zwischenstand. Er legt ihn mit der Marke `zwischenstand_hier` und dem festgeschriebenen `fenster_max_s` in die Verwaltungsdaten (Kern Regel 17, ADR-0002).
- Speicherbedarf: höchstens `zwischenstand_max` 2 × rund 442 KB, mit vollen Fachsystemen geschätzt bis 4-mal so viel.
- Fehlt der Zwischenstand beim Laden, entsteht er bei der Wiedergabe neu (Kern Regel 17).

**Auftrag.** Je Fenster gibt es eine Auftragsliste mit diesen Plätzen:
- je Maßnahme mit Platz ein Kontrollverlauf ohne diese Maßnahme;
- je Investition mit Platz einer ohne diese Investition;
- ab zwei Plätzen ein Verlauf ohne alle.

Je Auftrag werden gespeichert:
- die Eingriffs-ID;
- die Kommando-Art, das Ziel sowie der alte und neue Wert;
- der gezahlte Betrag aus dem Kommando, bei Käufen (W12; Nachweis Regel 6). Er kommt aus dem Kommando, nicht aus dem Hauptbuch und nicht aus Tags.
- der Versuchszähler;
- der Status.

**Fälligkeit.** Ein Auftrag ist fällig, sobald die Zielzeit seines Fensters feststeht. Das geschieht durch das Öffnen (bestätigt in `zuletzt_aktiv`), durch die `fenster_max_s`-Grenze oder durch einen neuen Eingriff. Fällige Aufträge rechnen im Nachweis-Vorlauf, der Rest neben Live.

**Reihenfolge.** Das älteste Fenster zuerst. Im Fenster laufen die Aufträge in Log-Reihenfolge, der Verlauf ohne alle zuletzt. Immer rechnet höchstens ein Kontrollrechner. Seine Arbeitskopie entsteht aus dem Zwischenstand und wird nach dem Ende verworfen. Die Ergebnisse eines Fensters werden erst freigegeben, wenn alle seine Aufträge fertig oder endgültig „nicht ermittelt“ sind (Nachweis Regel 7).

**Verdrängung (S2-a).** Es bleibt bei `zwischenstand_max` 2. Ein dritter Zwischenstand macht alle offenen Aufträge des ältesten Fensters zu „nicht ermittelt“ (Grund „Zwischenstand fehlt“). Die Lesesicht `verdraengt_bei_naechstem_eingriff` erlaubt der EO, das vor dem Bestätigen anzuzeigen; das ist eine optionale GDD-Folge-Änderung.

**Unterbrechungen.**
- Versteckter Tab: Der Rechner behält seinen Stand im Speicher.
- Neuladen oder Absturz: Neustart ab dem Zwischenstand, Versuch + 1; nach `kontroll_versuche_max` gilt „Versuche erschöpft“.
- Zurückstellen wegen Drosselung (ADR-0003) zählt keinen Versuch.

**Regeldaten-Wechsel (W15).** Hat der Spielstand eine andere `regeldaten_version` als der Build, verwirft der Lader Zwischenstände und offene Aufträge. Ihre Ergebnisse lauten „nicht ermittelt“ mit dem Grund „Regeldaten geändert“ (Nachweis Regel 12, Kern Z.406). Das ist gewollt: Ein Kontrollverlauf mit anderen Regeln wäre keine echte Differenz. Als Betriebsregel für Auslieferungen gilt: Ein Regeldaten-Versionssprung kostet jedem Spieler höchstens die offenen Nachweise von 2 Fenstern. Das steht in den Release-Notizen.

### 4. Speicher je Zeitpunkt

Gleichzeitig existieren höchstens:
- 4 Lauf-Forks;
- 6 Abschluss-Forks;
- 1 Kontroll-Arbeitskopie;
- 2 Zwischenstände.

Zusammen mit Live sind das 14 Zustände, rund 6,2 MB bei Spike-Größe (Rechnung und Faktor 4 in ADR-0001, Entscheidung 4).

### Architecture Diagram

```
Kern-Planer (je Bild)
 ├─ Hauptverlauf
 ├─ [nur Nachholen] Vorlauf ──▶ Kontrollrechner (fällig, ältestes Fenster)
 ├─ Prognose ──▶ Abschluss-Rechner (ältester zuerst) ──▶ Lauf-Rechner (n+1 Forks)
 │                        └─ ab Erstanzeige: ≥ kontroll_anteil_min an ──┐
 └─ Kontrolle ◀──────────────────────────────────────────────────────────┘
          Kontrollrechner: Zwischenstand (Verwaltungsdaten) → Arbeitskopie → Wert am Fensterende
          Ergebnisse je Fenster gemeinsam → Nachweis-Lesesicht → EO, Karte, Zeitraffer/Logbuch
```

### Implementation Guidelines

- Rechner **müssen** an Ereignisrändern enden und dürfen das übergebene Budget höchstens um `c_max_us` überschreiten.
- Prognose-Forks **dürfen nie** gespeichert werden; Kontrollaufträge **müssen** in den Verwaltungsdaten stehen und dürfen nicht zur Prüfsumme gehören (Kern Regel 26).
- Kontrollverläufe **müssen** mit dem Welt-Seed ziehen, Prognose-Forks mit dem Ersatz-Seed (Kern Regel 25).
- Es **darf nie** mehr als ein Kontrollrechner gleichzeitig rechnen.
- Der Nachweis **darf nie** einen Wert schätzen; ohne fertigen Kontrollverlauf lautet das Ergebnis „nicht ermittelt“.

## Alternatives Considered

### Alternative 1: Getrennte Budgets statt gemeinsamer Rangfolge
- **Description**: Feste Prozentanteile je Rechnerart, auch ohne Arbeit reserviert.
- **Pros**: Einfach vorhersagbar.
- **Cons**: Verschenkt Budget, wenn eine Art nichts zu tun hat.
- **Estimated Effort**: gleich.
- **Rejection Reason**: Die Rangfolge mit Mindestanteil nutzt das Budget voll.

### Alternative 2: Kontrollverläufe nach jedem Besuch sofort und vollständig im Hintergrund
- **Description**: Rechnen nach dem Eingriff, solange der Tab offen ist.
- **Pros**: Frühere Ergebnisse.
- **Cons**: Das Fensterende steht erst beim nächsten Öffnen fest; vorher gibt es keine Zielzeit.
- **Estimated Effort**: —
- **Rejection Reason**: Nicht möglich, weil die Zielzeit fehlt (Kern Regel 17).

### Alternative 3: Prognose-Abschlüsse speichern und nach dem Laden fortsetzen
- **Description**: Fork-Zustände der Abschlüsse in den Spielstand.
- **Pros**: Weniger „Abgelegt unvollständig“.
- **Cons**: Bis 6 × 442 KB zusätzlicher Spielstand je Sicherung; widerspricht Prognose Regel 15.
- **Estimated Effort**: höher.
- **Rejection Reason**: Widerspricht einer Approved-GDD; der Nutzen ist klein.

## Consequences

### Positive
- Prognose OQ 8 ist beantwortet. Eine Schnittstelle für alle Rechner ist leicht zu testen (Fake-Budget).
- Der Nachweis verhungert beim Planen nicht.

### Negative
- Zwischenstände vergrößern jede Sicherung um bis zu 2 × 442 KB (Kodierdauer offen, ADR-0002).
- Ein Regeldaten-Versionssprung kostet offene Nachweise.

### Neutral
- Die Reihenfolge der Kontrollverläufe im Fenster ist fest; das hat keinen Einfluss auf Ergebnisse, nur auf deren Wartezeit.

## Risks

- **Prognose-Lauf mit Platzhalterwerten 15,5 s** und 3 Abschlüssen rund 20 s „wird gerechnet“. *Gegenmaßnahme:* Messung A; danach `kontroll_anteil_min`, `abschluesse_max` und die Messpunkte anpassen.
- **Zwischenstand-Kodieren zu lang für ein Bild.** *Gegenmaßnahme:* Kodieren in Scheiben (ADR-0002, offene Messung).
- **Versuche erschöpft auf iPhone** durch häufig verworfene Tabs. *Gegenmaßnahme:* Nachweis-Vorlauf (ADR-0001); Messung der Abbruchrate in der Test-Messung.

## GDD Requirements Addressed

TR-IDs vorläufig, aus `docs/architecture/tr-baseline-vorlaeufig.md`, Teil B, sowie TR-kern aus ADR-0001.

| Anforderung | Quelle | Wie erfüllt |
|---|---|---|
| Rechenreihenfolge Prognose/Kontrolle (OQ 8) | Prognose Regel 11, OQ 8; TR-prognose (provisional) | Rechner-Schnittstelle und Planer |
| Lauf mit n + 1 Forks, Abschlüsse, Ablage | Prognose Regeln 3, 12, 13; TR-prognose (provisional) | Abschnitt 2 |
| Verwerfen bei Pausiert und Rückfall | Prognose Regeln 10, 15 | Abschnitt 2 |
| Ergebnis beim Öffnen | Nachweis Z.250, AC-55 | Fälligkeit und Vorlauf |
| Ältestes rechnet zuerst | Nachweis Z.252, Kern Z.422 | Reihenfolge, Verdrängung |
| Gemeinsame Freigabe je Fenster | Nachweis Regel 7 | Abschnitt 3 |
| Kaufpreis je Eingriff | Nachweis Regel 6, AC-31, OQ 8 | Auftrag speichert Betrag aus dem Kommando |
| Gründe „nicht ermittelt“ | Nachweis Regel 12 | Verdrängung, Versuche, Regeldaten |
| Kontingente und Rest | Kern Regel 18; TR-kern-007 | Auftragsliste |
| Fork mit Ersatz-Seed | Kern Regel 25; TR-kern-010 | Guidelines |

## Performance Implications

- **CPU (Wanduhr):**
  - Ein Kontrollverlauf über 48 h kostete gemessen 1 683 ms mit künstlichen Ereignissen.
  - Sechs Verläufe sind hochgerechnet ≈ 2 525 ms (D5), wartet auf Messung A.
  - Ein Prognose-Lauf dauert 3,2 s (Spike-Werte) bzw. 15,5 s (Platzhalter), wartet auf Messung A.
- **Speicher:** rund 6,2 MB bei Spike-Größe.
- **Spielstand:** bis 2 Zwischenstände in den Verwaltungsdaten.

## Migration Plan

Kein bestehender Code.

## Validation Criteria

- AC-Vorschlag: Bei 2 offenen Fenstern und einem neuen Eingriff werden die Aufträge des ältesten Fensters „nicht ermittelt“ mit Grund „Zwischenstand fehlt“, und die Lesesicht meldete das vorher über `verdraengt_bei_naechstem_eingriff`.
- AC-Vorschlag: Neuladen während eines Kontrollverlaufs erhöht den Versuchszähler um 1; Zurückstellen wegen Drosselung erhöht ihn nicht.
- AC-Vorschlag: Ein Regeldaten-Versionssprung verwirft Zwischenstände; alle offenen Aufträge lauten „nicht ermittelt“ mit Grund „Regeldaten geändert“.
- AC-Vorschlag: Mit Fake-Budget erhält der Abschluss-Rechner vor dem Lauf-Rechner Budget, und Kontrollrechner erhalten nach der Erstanzeige mindestens `kontroll_anteil_min`.
- Messung A bestätigt oder ersetzt die Rechenzeiten.

## Related Decisions

- ADR-0001 Simulationskern; ADR-0002 Spielstand; ADR-0003 Host (Drosselung); ADR-0004 Regeldaten (Querprüfungen); ADR-0007 Darstellung
- `design/gdd/prognose.md`, `design/gdd/nachweis.md`, `design/gdd/simulationskern.md`
- `production/estimates/pruefpunkt-a-messliste.md`
