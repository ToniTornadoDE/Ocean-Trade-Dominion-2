# Story 016: Satz mit Was und Warum, Gründe und Zusätze

> **Epic**: Nachweis
> **Status**: Blocked — BLOCKED: hängt an `production/epics/nachweis/story-007-alter-wert-und-erl-ti.md`; jedes „Was“ einer Maßnahme („von {alt} auf {neu}“) und jeder Satz „{Was}: {Grund}“ braucht den alten Wert. Ohne ihn sind nur Investitions-Sätze und Zusätze prüfbar
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: M (etwa 1 Tag)
> **Manifest Version**: 2026-12-19
> **Last Updated**: 2026-12-20 (angelegt mit /create-stories, Review lean)

## Context

**GDD**: `design/gdd/nachweis.md` (Regeln 9, 12 und 14; UI Requirements: Satz, Sonderbausteine, „Nicht ermittelt“, Zahlen- und Zeitformat; Edge Cases „Fenster kürzer als ein Umlauf“, „Linie aufgelöst“, „Linien- oder Kaikauf“; AC-34, AC-42, AC-46, AC-47)
**Requirement**: `TR-nachweis-012` (Lesesicht trägt Satz, Betrag, „aufgelöst“)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Der Satz lautet „{Was}: {Warum}.“ bzw. „{Was}.“ ohne Ursache; „nicht ermittelt“ lautet „{Was}: {Grund}“. Dazu kommen die Zusätze „kurzes Fenster“, „Fenster 48 h“, „aufgelöst“, „noch kein Schiff zugeteilt“ und „Einmalig gezahlt“. Alle Texte stehen in der String-Tabelle unter `nachweis.*`, nicht im Code. Die Kriterien gelten **vorläufig: UX-Spezifikation**, bis `/ux-design` für Rückkehr-Ansicht und Logbuch vorliegt (UX-Flag des GDD).

**ADR Governing Implementation**: ADR-0007: Darstellung (Lesesichten als einziger Leseweg der Darstellung); ADR-0005: Fachsystem-Modulvertrag (§7 Lesewege des Nachweises: Liniennetz für Umlauf, Investitionen)
**ADR Decision Summary**: Die Darstellung liest nur Lesesichten; der Nachweis stellt die Bausteine des Satzes dort bereit. Den Umlauf liest der Nachweis über den Leseweg Liniennetz.
**ADR Version**: 2026-12-11 (ADR-0007); 2026-12-11 (ADR-0005)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Texte aus einer Datendatei unter `assets/data/darstellung/` (Vorbild `einstieg_texte.json`, `gruendungsblatt_texte.json`); Zahlenformat ohne Fließkomma.

**Control Manifest Rules (Presentation / Global)**:
- Required: Die Darstellung liest Spielzustand nur über Lesesichten (ADR-0007).
- Forbidden: Fließkomma, auch beim Formatieren von Geld und Dauer.

---

## Acceptance Criteria

*Aus `design/gdd/nachweis.md` (AC-34, AC-42, AC-46, AC-47), auf diese Story zugeschnitten (vorläufig: UX-Spezifikation):*

- [ ] **AC-1 Was und Warum (GDD AC-34).** GIVEN E1 aus GDD AC-19, THEN lautet der Satz „Takt A von 24 h auf 12 h: 120 TEU mehr abgeliefert.“ GIVEN `ursache` = 0, THEN nennt er nur das Was. Die Gründe „nicht ermittelt“ lauten wie in der Tabelle der UI Requirements, mit den Zahlen aus Story 004 bzw. den Kontingenten und `kontroll_versuche_max`.
- [ ] **AC-2 Kurzes Fenster (GDD AC-42).** GIVEN E1 auf Linie A (Umlauf 43 200 s) und ein Fenster von 10 800 s, THEN gilt die Stufe, und der Satz ergänzt „Das Fenster war kürzer als ein Umlauf (3 h von 12 h); spätere Wirkung fehlt.“ Bei 43 200 s und bei `grundsatz_setzen` fehlt der Hinweis. X ist `t_ende − t_i`; Minuten abgerundet, Stunden mit `rund_div` gerundet.
- [ ] **AC-3 Investition (GDD AC-46).** GIVEN E1 `linie_kaufen` über 2 000 000 auf eine neue Linie ohne Schiffe, THEN enthält BE den Preis nicht, die Stufe ist 0, `vergleich` = 9, und der Satz ergänzt „noch kein Schiff zugeteilt“; unter dem Betrag steht „Einmalig gezahlt: 20 000,00 Geld“ (Betrag aus dem Eintrag, Story 006).
- [ ] **AC-4 Linie aufgelöst (GDD AC-47).** GIVEN E1 `takt_setzen(A, …)` und A ist im selben Fenster aufgelöst, THEN hat E1 Stufe und Betrag, der Eintrag meldet keine Bahn und keine Kerbe und trägt den Zusatz „aufgelöst“. Bei einer im Fenster aufgelösten Linie gilt der Umlauf zum Zeitpunkt der Auflösung.

---

## Implementation Notes

- Der Satz braucht den alten Wert (Story 007, blockiert). Bis dahin sind nur die Bausteine ohne „von {alt}“ prüfbar.
- Den Umlauf liest der Nachweis zum Fensterende über das Liniennetz (`umlauf_s`, liniennetz/022); im Fenster aufgelöste Linien brauchen den Wert zur Auflösung, also hält der Nachweis ihn beim Sichern bzw. aus der Lesesicht „Aufgelöst“.
- Geld: Rohzahl / `skala_geld`, zwei Nachkommastellen, Dezimalkomma, schmales Leerzeichen, „+“ oder U+2212; Dauer: unter 1 h Minuten abgerundet, sonst ganze Stunden gerundet.
- Ob der Nachweis fertige Sätze oder Bausteine mit Werten in die Lesesicht legt, entscheidet `/dev-story` zusammen mit Story 020; die Texte bleiben in jedem Fall in der Datendatei.

---

## Out of Scope

- Story 017: Rücknahme.
- Karte und Liste zeichnen (Presentation-Epics Karte und Netzdarstellung sowie Zeitraffer, Rückkehr, Logbuch; noch ohne Epic).

---

## Files

- `assets/data/darstellung/nachweis_texte.json` (neu)
- `src/systeme/nachweis/nachweis_satz.gd` (neu)
- `tests/unit/nachweis/nachweis_satz_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/nachweis/nachweis_satz_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/nachweis/story-015-fertigstellen-rest-und-zusammen.md`, `production/epics/nachweis/story-007-alter-wert-und-erl-ti.md`, `production/epics/liniennetz/story-022-lesesicht-je-linie.md`
- Unlocks: `production/epics/nachweis/story-017-ruecknahme.md`, `production/epics/nachweis/story-020-lesesicht-des-nachweises.md`
