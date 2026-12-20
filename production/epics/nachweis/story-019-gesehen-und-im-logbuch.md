# Story 019: Zustände Gesehen und Im Logbuch

> **Epic**: Nachweis
> **Status**: Complete
> **Layer**: Feature
> **Type**: Integration
> **Estimate**: M (etwa 1 Tag)
> **Manifest Version**: 2026-12-19
> **Last Updated**: 2026-12-20 (umgesetzt, In Review; angelegt mit /create-stories, Review lean; am selben Tag nach ADR-0015 angepasst)

## Context

**GDD**: `design/gdd/nachweis.md` (States and Transitions, Zeilen Bereit, Gesehen, Im Logbuch; AC-38 Teil Gesehen und Im Logbuch, AC-56)
**Requirement**: `TR-nachweis-006` (Zustandsautomat je Eintrag)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Bereit wird Gesehen im Auslöser der Folge (Visual/Audio, „Schließen der Striche“, Schritt 0), auch wenn die Folge ohne Animation endet; Gesehen wird Im Logbuch, wenn der Besuch endet. Den Auslöser kennt nur die Darstellung (Karte), das Besuchsende nur der Kern (`Besuch`). Der Einstieg wartet heute schon auf den Wechsel nach Gesehen (`Teil2Bedingung.nachweis_gesehen`, einstieg/009). ADR-0015 (Lücke 3) legt beide Wege fest: Das Besuchsende meldet der Kern mit `NachweisPort.besuch_begonnen(spielzeit_s)` (Option 3a, simulationskern/069); den Auslöser der Folge meldet die Karte dem Host mit `nachweis_folge_begonnen(t_z)`, und der Host ruft `Nachweis.folge_begonnen(t_z)` (Option 3c, host/028). Der Nachweis meldet den Wechsel nach Gesehen genau einmal über sein Signal `gesehen(t_z)`, das der Host an `Teil2Bedingung.nachweis_gesehen()` bindet.

**ADR Governing Implementation**: ADR-0015: Schnittstellen des Nachweises (Lücke 3 = 3a und 3c); ADR-0006: Prognose- und Nachweis-Pipeline (§3 Aufrufweg); ADR-0007: Darstellung (Lesesichten als einziger Leseweg; Quittung `nachweis_folge_begonnen` als einzige Meldung der Karte an den Nachweis, Nachtrag 2026-12-20); ADR-0005: Fachsystem-Modulvertrag (§7 Zeilen Karte, Zeitraffer/Logbuch)
**ADR Decision Summary**: Der Kern meldet ein festgestelltes Öffnen mit `besuch_begonnen(spielzeit_s)`; Einträge auf Gesehen werden dann Im Logbuch, ein Neuladen ohne Öffnen ruft nichts. Die Karte quittiert den Beginn der Schließ-Folge über `Host.nachweis_folge_begonnen(t_z)`; `Nachweis.folge_begonnen(t_z) -> bool` setzt alle Einträge des Fensters von Bereit auf Gesehen und meldet `gesehen(t_z)` genau einmal je Wechsel. Eine zweite Meldung, eine Meldung für ein Fenster, das nicht auf Bereit steht, oder eine unbekannte `t_z` ändert nichts und meldet nichts. Sonst liest die Darstellung nur über `LesesichtPort`.
**ADR Version**: 2026-12-20 (ADR-0015); 2026-12-11 (ADR-0006); 2026-12-20 (ADR-0007, Nachtrag nach ADR-0015); 2026-12-11 (ADR-0005)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine Engine-API nach dem Stichtag.

**Control Manifest Rules (Feature / Presentation)**:
- Forbidden: Die Darstellung schreibt nie in Kernzustand oder Verwaltungsdaten (ADR-0007); einzige Ausnahme ist die Quittung `Host.nachweis_folge_begonnen` (ADR-0015, abgeschlossene Liste). Die Darstellung hält keine Referenz auf den Nachweis.

---

## Acceptance Criteria

*Aus `design/gdd/nachweis.md` (AC-38, AC-56), auf die Nachweis-Seite zugeschnitten:*

- [x] **AC-1 Gesehen (GDD AC-56, erster Teil).** GIVEN ein Nachweis auf Bereit, WHEN die App geöffnet wird und die Folge beginnt (Schritt 0), THEN ist er Gesehen und meldet die Kerbe, bis der Besuch endet (Pause ≥ `besuch_pause_s`). Endet die Folge ohne Animation (reduzierte Bewegung, Bahn außerhalb, keine Bahn), ist er im selben Bild Gesehen.
- [x] **AC-2 Im Logbuch (GDD AC-56, zweiter Teil; AC-38 Rest).** WHEN der nächste Besuch beginnt, THEN ist der Eintrag Im Logbuch, und die Lesesicht meldet keine Kerbe mehr. Mit Story 018 durchläuft ein Eintrag alle sieben Zustände in der Reihenfolge von GDD AC-38, auch mit einem Neuladen im selben Besuch: Ein Laden ohne festgestelltes Öffnen ruft `besuch_begonnen` nicht, und ein Eintrag auf Gesehen bleibt Gesehen.
- [x] **AC-3 Fertig im Besuch (GDD AC-56, dritter Teil).** GIVEN ein Fenster wird während eines Besuchs fertig und die Karte ist frei, THEN ist der Nachweis sofort Gesehen; ist ein Panel offen, bleibt er Bereit, bis es schließt und die Folge beginnt.
- [x] **AC-4 Signal `gesehen` genau einmal je Wechsel (ADR-0015 Lücke 3).** GIVEN ein Fenster auf Bereit, WHEN `folge_begonnen(t_z)` zweimal hintereinander kommt, THEN liefert der erste Aufruf `true` und sendet `gesehen(t_z)` genau einmal; der zweite liefert `false` und sendet nichts. Eine unbekannte `t_z` oder ein Fenster in einem anderen Zustand liefert `false` ohne Signal. Einträge auf Bereit bleiben bei `besuch_begonnen` auf Bereit.

---

## Implementation Notes

- Der Auslöser der Folge und „Karte frei“ gehören dem Presentation-Epic Karte und Netzdarstellung (noch ohne Epic); diese Story baut nur die Nachweis-Seite. Für AC-3 ruft der Test `folge_begonnen` so, wie die Karte es nach „Karte frei“ bzw. nach dem Schließen des Panels täte.
- Weg nach ADR-0015: `besuch_begonnen` kommt über `NachweisPort` (simulationskern/069); `folge_begonnen(t_z)` und das Signal `gesehen(t_z)` baut diese Story in `nachweis.gd`, die Weiterleitung und die Bindung an `Teil2Bedingung.nachweis_gesehen` baut host/028. `Teil2Bedingung.nachweis_gesehen` erwartet genau einen Aufruf je Wechsel; AC-4 sichert das auf der Nachweis-Seite.

---

## Out of Scope

- Schließ-Folge auf der Karte und GDD AC-74 (Presentation).

---

## Files

- `src/systeme/nachweis/nachweis_zustand.gd`
- `src/systeme/nachweis/nachweis.gd` (`folge_begonnen`, Signal `gesehen`, `besuch_begonnen`)
- `tests/integration/nachweis/nachweis_gesehen_logbuch_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/nachweis/nachweis_gesehen_logbuch_test.gd` — must exist and pass

**Status**: [x] Created, 9 Fälle grün

---

## Dependencies

- Depends on: `production/epics/nachweis/story-018-zustandsautomat-und-fenster-halten.md`, `production/epics/simulationskern/story-069-port-erweiterung-nachweis.md`, `production/epics/host/story-028-nachweis-quittung-weiterleiten.md`
- Unlocks: `production/epics/nachweis/story-020-lesesicht-des-nachweises.md`

---

## Completion Notes

- `Nachweis`: Signal `gesehen(t_z)`, `folge_begonnen(t_z) -> bool` (Bereit -> Gesehen, ganzes Fenster, Signal einmal je Wechsel), `besuch_begonnen` (Gesehen -> Im Logbuch, danach `fenster_begrenzen()`). `nachweis_zustand.gd` und `nachweis_fenster.gd` blieben unverändert.
- AC-1/AC-4: `test_ac4_folge_begonnen_setzt_gesehen_und_meldet_einmal`, `test_ac1_alle_eintraege_des_fensters_werden_gesehen`, `test_ac4_unbekannte_zeit_und_falscher_zustand_aendern_nichts`. AC-2: `test_ac2_besuch_begonnen_setzt_gesehen_auf_im_logbuch`, `test_ac2_ohne_besuch_begonnen_bleibt_gesehen_gesehen`, `test_ac2_zustandsfolge_alle_sieben_in_reihenfolge`, `test_ac2_besuch_begonnen_begrenzt_die_fenster_erneut`. AC-3: Nachweis-Seite ist `folge_begonnen` nach "Karte frei"; "Bereit bleibt Bereit" in `test_ac4_bereit_bleibt_bei_besuch_begonnen_bereit`. Die Kerbe selbst (Lesesicht) ist Story 020, "Karte frei" gehört dem Presentation-Epic.
- Ein Neuladen ruft `besuch_begonnen` nicht (Kern, 069); der Nachweis hält ohnehin keine Fenster über das Laden hinaus.
- Abschluss (Koordinator, 2026-12-20): Unabhängiges Review APPROVE ohne Blocker. Hinweise: GDD-Zustandstabelle Zeile 78 („wenn dieser Besuch endet“) ist gegen AC-56 veraltet; AC-3 (Panel offen) ist erst in der Karte prüfbar. Eigene Läufe grün: unit und integration nachweis, unit simulationskern, unit prognose.
