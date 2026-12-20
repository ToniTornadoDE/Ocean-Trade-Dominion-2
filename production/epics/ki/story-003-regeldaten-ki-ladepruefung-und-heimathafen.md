# Story 003: Regeldaten-Abschnitt `ki`: Laden, Ladeprüfung und Heimathafen aus den Daten

> **Epic**: KI-Reederei
> **Status**: Ready
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: M (4 bis 8 h)
> **Manifest Version**: 2026-12-20
> **Last Updated**: 2026-12-20

## Context

**GDD**: `design/gdd/ki-reederei.md` (Regeln 1, 2; Formulas; Edge Cases „Start und Heimathafen“; AC-4 Z.461, AC-5 Z.462, AC-6 Z.463–474, AC-7 Z.476)
**Requirement**: `TR-ki-010`; Teil von `TR-ki-001`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die neun KI-Werte stehen heute nirgends in den Regeldaten; `HostSysteme.KI_HEIMATHAEFEN` (`{2: 5}`) ist ein Platzhalter in `src/host/host_systeme.gd`. Diese Story liest den Abschnitt `ki` mit dem eigenen Zahlenparser, prüft ihn mit Kreuzprüfungen gegen Fracht (`deckel_teu`), Weltdaten (`kapazitaet`) und Engpass (`stau_dauer_s`) und ersetzt den Platzhalter. Den übrigen Startzustand aus AC-4 (Kasse, Region, Startlinie, Startschiff, Grundsätze, Abschnitt `ki`) bauen schon `investitionen/story-006` und `ki/story-001`; hier wird nur die Herkunft des Heimathafens geprüft und der ganze Startzustand einmal mit echten Regeldaten bestätigt.

**ADR Governing Implementation**: ADR-0004: Regeldaten, Weltdaten und Datenformat; ADR-0005 (§6 Besitzer; §8 mit Nachtrag 2026-12-20: Investitionen → Reederei-Identität, `identitaet_lesen()`, nur `spieler_heimathafen`, gelesen in `startzustand_anlegen`); ADR-0011 (§5 KI-Namen in NFC)
**ADR Decision Summary**: Verhaltenswerte sind Klasse A und Teil der Regeldaten-Version; die Ladeprüfung weist ungültige Daten ganz ab, die alten bleiben gültig. KI-Namen werden beim Laden in `vergleichsform` gebracht, Namen nicht in NFC weist der Lader ab. Investitionen liest den Heimathafen des Spielers aus der Identität statt fest Hafen 1; erst damit kann der Startzustand den Ersatzhafen der KI wählen (AC-5).
**ADR Version**: ADR-0004 2026-11-23; ADR-0005 2026-12-11 (Nachtrag §8 vom 2026-12-20, vom Nutzer freigegeben am 2026-12-20); ADR-0011 2026-12-14

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: JSON-Zahlen nie über `JSON.parse` als Zahl lesen, sondern über den eigenen Zahlenparser (ADR-0004, Risiko HIGH für JSON-Verhalten); typisierte Überschreibungen mit explizitem `return` (4.7).

**Control Manifest Rules (Core Layer)**:
- Required: KI-Namen beim Laden einmal in `vergleichsform`; Daten mit KI-Namen nicht in NFC abweisen — Z.387 (ADR-0011 §5).
- Required: Besitzer 2 bis 4 KI-Reederei; Konto mit `quelle = besitzer · 2^23 + (2^23 − 1)` — Z.362.

---

## Acceptance Criteria

*Aus `design/gdd/ki-reederei.md`, auf diese Story zugeschnitten:*

- [ ] **AC-6** (Z.463) GIVEN `KI0`, WHEN je ein Wert geändert geladen wird, THEN gilt die Tabelle Z.465–474: angenommen `ki_takt_s` 1800/3600/7200/86 400, `ki_schwelle_teu` 1/600, `ki_last_pm` 500/2000, `ki_hochsee_sm` 100/1001, `ki_ruhe_s` 21 600/604 800, `ki_reserve_tage` 0/10, `ki_heimathaefen` [2 → 5], `ki_heimathafen_ersatz` 1; abgelehnt `ki_takt_s` 1200/5000/172 800, `ki_schwelle_teu` 0/601, `ki_last_pm` 499/2001, `ki_hochsee_sm` 99/1002, `ki_ruhe_s` 21 599/604 801, `ki_reserve_tage` 11, ein Heimathafen in einer Region mit nur einem Hafen (`IN-Solo`), `ki_heimathafen_ersatz` 6 (dieselbe Region wie der Heimathafen). Eine Ablehnung lässt das Laden scheitern, die alten Regeldaten bleiben gültig.
- [ ] **AC-7** (Z.476, Config) GIVEN die Regeldaten-Datei des MVP, WHEN der Smoke-Check sie lädt, THEN enthält sie die neun `KI0`-Schlüssel mit den Startwerten; `ki_name` ist Klasse B, die übrigen Klasse A; `ki_zug_us` steht nicht in den Regeldaten.
- [ ] **AC-4** (Z.461; erfüllt Investitionen AC-22 für Besitzer 2) GIVEN `KI-Welt`, `KI0` und `IN0`, WHEN die Welt bei +0 entsteht, THEN kommt der Heimathafen 5 aus `ki_heimathaefen` (nicht aus `HostSysteme.KI_HEIMATHAEFEN`), und Besitzer 2 hat `kasse` 10 000 000, `schuld` 0, Region 3, Linie [5, 6] auf Stufe 0 mit `quelle` 20 971 520, einen K mit 20 971 521 an Hafen 5 zugeteilt, Grundsätze `zuerst_da`, `aelteste`, `voll_laden`, Schlüssel `ki` mit `grundsatz_seit` 0/0; E ist 0, keine Eingriffs-ID verbraucht.
- [ ] **AC-5** (Z.462) GIVEN `KI-Welt` und Besitzer 1 mit Heimathafen 6 (Region 3), WHEN die Welt bei +0 entsteht, THEN hat Besitzer 2 den Heimathafen 1: Region 1, Linie [1, 2] mit `quelle` 20 971 520, ein K mit 20 971 521 an Hafen 1; Besitzer 1 hat Region 3 und Linie [6, 5].

---

## Implementation Notes

- Muster `src/systeme/investitionen/investitionen_regeldaten.gd` (`pruefen`, `aus_abschnitt`, `_bereich`): neue Klasse `KiRegeldaten` mit `pruefen(w, kreuzwerte)` und Gettern.
- Kreuzprüfungen: `ki_takt_s` teilt 86 400 und liegt in 1800–86 400; `ki_schwelle_teu ≤ deckel_teu`; `ki_last_pm ≤ 1000 · deckel_teu / max(kapazitaet)`; `ki_ruhe_s ≥ stau_dauer_s`; Heimathafen-Region hat zwei Häfen; Ersatzhafen existiert und liegt in einer anderen Region.
- Der Host reicht `ki_heimathaefen` und Ersatzhafen an `Investitionen` weiter (heute `KI_HEIMATHAEFEN`); die Konstante entfällt, `tests/integration/investitionen/investitionen_eingriffs_ids_test.gd` liest danach aus den Regeldaten.
- AC-5: Den Startzustand der KI legt Investitionen nach Regel 15 an; den Heimathafen des Spielers liest sie nach ADR-0005 §8 (Nachtrag 2026-12-20) aus `identitaet_lesen()` (`spieler_heimathafen`). Diese Story liefert nur `ki_heimathaefen` und `ki_heimathafen_ersatz` aus den Regeldaten; liegt der Heimathafen des Spielers in der Region des KI-Heimathafens, nimmt Investitionen den Ersatzhafen. Die KI selbst liest dafür keine Identität. Bleibt eine Lücke, wählt die Story den Weg mit der kleinsten Änderung und vermerkt ihn unter „Calls beyond the design“.

---

## Out of Scope

- Ereignis `ki_zug` und sein Phaseneintrag (story-004). Änderungen an `design/` und `docs/`.

---

## Files

- `src/systeme/ki/ki_regeldaten.gd` (neu)
- Regeldaten-Datei des MVP (Abschnitt `ki` ergänzen) und Lader im Host (`src/host/host_laden.gd`, `src/host/host_systeme.gd`: Konstante ersetzen)
- `tests/unit/ki/ki_regeldaten_test.gd` (neu), `tests/integration/ki/ki_startzustand_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/ki/ki_regeldaten_test.gd` und `tests/integration/ki/ki_startzustand_test.gd` — must exist and pass
- Config (AC-7): Smoke-Check der MVP-Regeldaten (`production/qa/smoke-[date].md`), ADVISORY

**Status**: [ ] Not yet created

---

## Open Points

- **AC-7 Zählung:** Der Text nennt „neun `KI0`-Schlüssel“ und „die acht Zahlenwerte und `ki_heimathaefen` sind Klasse A, `ki_name` ist Klasse B“. Das ergibt zehn Schlüssel. `KI0` (Z.442) hat neun: sieben Zahlenwerte (`ki_takt_s`, `ki_reserve_tage`, `ki_hochsee_sm`, `ki_schwelle_teu`, `ki_last_pm`, `ki_ruhe_s`, `ki_heimathafen_ersatz`), `ki_heimathaefen`, `ki_name`. Die Story prüft die neun Schlüssel aus `KI0`; die Zahl „acht“ ist im GDD berichtigt (Anpassung 2026-12-20, vom Nutzer freigegeben): jetzt „sieben Zahlenwerte“.
- **ADR-0011** ist für `ki_name` maßgeblich, steht aber nicht in den Governing ADRs des Epics (Accepted, 2026-12-14).

---

## Dependencies

- Depends on: `production/epics/ki/story-002-testgeruest-fixtures-und-protokolle.md`, `production/epics/investitionen/story-002-regeldaten-investitionen-laden-und-pruefen.md`, `production/epics/investitionen/story-006-startzustand-nach-regel-15.md`
- Wartet auf (ohne Story): Anpassung von Investitionen an den Nachtrag ADR-0005 §8 vom 2026-12-20 (Spieler-Heimathafen aus `identitaet_lesen()` statt fest Hafen 1, `src/systeme/investitionen/`); in Arbeit in der Session „Heimathafen aus Identität“. Ohne sie ist AC-5 nicht prüfbar.
- Unlocks: `production/epics/ki/story-004-ereignis-ki-zug-und-takt.md`
