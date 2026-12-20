# Story 003: Regeldaten-Abschnitt `ki`: Laden, Ladeprüfung und Heimathafen aus den Daten

> **Epic**: KI-Reederei
> **Status**: Complete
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

- [x] **AC-6** (Z.463) GIVEN `KI0`, WHEN je ein Wert geändert geladen wird, THEN gilt die Tabelle Z.465–474: angenommen `ki_takt_s` 1800/3600/7200/86 400, `ki_schwelle_teu` 1/600, `ki_last_pm` 500/2000, `ki_hochsee_sm` 100/1001, `ki_ruhe_s` 21 600/604 800, `ki_reserve_tage` 0/10, `ki_heimathaefen` [2 → 5], `ki_heimathafen_ersatz` 1; abgelehnt `ki_takt_s` 1200/5000/172 800, `ki_schwelle_teu` 0/601, `ki_last_pm` 499/2001, `ki_hochsee_sm` 99/1002, `ki_ruhe_s` 21 599/604 801, `ki_reserve_tage` 11, ein Heimathafen in einer Region mit nur einem Hafen (`IN-Solo`), `ki_heimathafen_ersatz` 6 (dieselbe Region wie der Heimathafen). Eine Ablehnung lässt das Laden scheitern, die alten Regeldaten bleiben gültig.
- [x] **AC-7** (Z.476, Config) GIVEN die Regeldaten-Datei des MVP, WHEN der Smoke-Check sie lädt, THEN enthält sie die neun `KI0`-Schlüssel mit den Startwerten; `ki_name` ist Klasse B, die übrigen Klasse A; `ki_zug_us` steht nicht in den Regeldaten.
- [x] **AC-4** (Z.461; erfüllt Investitionen AC-22 für Besitzer 2) GIVEN `KI-Welt`, `KI0` und `IN0`, WHEN die Welt bei +0 entsteht, THEN kommt der Heimathafen 5 aus `ki_heimathaefen` (nicht aus `HostSysteme.KI_HEIMATHAEFEN`), und Besitzer 2 hat `kasse` 10 000 000, `schuld` 0, Region 3, Linie [5, 6] auf Stufe 0 mit `quelle` 20 971 520, einen K mit 20 971 521 an Hafen 5 zugeteilt, Grundsätze `zuerst_da`, `aelteste`, `voll_laden`, Schlüssel `ki` mit `grundsatz_seit` 0/0; E ist 0, keine Eingriffs-ID verbraucht.
- [x] **AC-5** (Z.462) GIVEN `KI-Welt` und Besitzer 1 mit Heimathafen 6 (Region 3), WHEN die Welt bei +0 entsteht, THEN hat Besitzer 2 den Heimathafen 1: Region 1, Linie [1, 2] mit `quelle` 20 971 520, ein K mit 20 971 521 an Hafen 1; Besitzer 1 hat Region 3 und Linie [6, 5].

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

**Status**: [x] Erstellt: `tests/unit/ki/ki_regeldaten_test.gd`, `tests/integration/ki/ki_regeldaten_laden_test.gd`, `tests/integration/ki/ki_startzustand_test.gd`; Smoke-Check `production/qa/smoke-2026-12-20-ki-regeldaten.md`

---

## Open Points

- **AC-7 Zählung:** Der Text nennt „neun `KI0`-Schlüssel“ und „die acht Zahlenwerte und `ki_heimathaefen` sind Klasse A, `ki_name` ist Klasse B“. Das ergibt zehn Schlüssel. `KI0` (Z.442) hat neun: sieben Zahlenwerte (`ki_takt_s`, `ki_reserve_tage`, `ki_hochsee_sm`, `ki_schwelle_teu`, `ki_last_pm`, `ki_ruhe_s`, `ki_heimathafen_ersatz`), `ki_heimathaefen`, `ki_name`. Die Story prüft die neun Schlüssel aus `KI0`; die Zahl „acht“ ist im GDD berichtigt (Anpassung 2026-12-20, vom Nutzer freigegeben): jetzt „sieben Zahlenwerte“.
- **`ki_name` (Klasse B) fehlt noch (offen, eigene Story nötig):** Er stand in der Fixture im abdruckpflichtigen Abschnitt `ki`, das ist faktisch Klasse A und widerspricht ADR-0004 §5 und AC-7. Dieser Stand lässt ihn aus dem Abschnitt `ki` (MVP-Datei und Fixture) weg; `KiWelt.KI0` behält ihn als Testkonstante. Die Klasse-B-Datei kennt ihn noch nicht: ADR-0004 §5 Nachtrag „neue Gruppe braucht eine Story, die sie im Lader anlegt“. Offen sind die Gruppe `ki` in `vorgaben.json` und `stellschrauben.json`, die NFC-Prüfung und `vergleichsform` nach ADR-0011 §5 (der Lader braucht dafür `UnicodeTabellen`) und die Übergabe an `Host._gruendungsdaten_bauen`, das heute ein leeres `PackedStringArray()` reicht. Folge für AC-7: Die MVP-Datei trägt acht Klasse-A-Schlüssel, der neunte (`ki_name`) wartet auf diese Story.
- **ADR-0011** ist für `ki_name` maßgeblich, steht aber nicht in den Governing ADRs des Epics (Accepted, 2026-12-14).

---

## Dependencies

- Depends on: `production/epics/ki/story-002-testgeruest-fixtures-und-protokolle.md`, `production/epics/investitionen/story-002-regeldaten-investitionen-laden-und-pruefen.md`, `production/epics/investitionen/story-006-startzustand-nach-regel-15.md`
- Wartet auf (ohne Story): Anpassung von Investitionen an den Nachtrag ADR-0005 §8 vom 2026-12-20 (Spieler-Heimathafen aus `identitaet_lesen()` statt fest Hafen 1, `src/systeme/investitionen/`); in Arbeit in der Session „Heimathafen aus Identität“. Ohne sie ist AC-5 nicht prüfbar.
- Unlocks: `production/epics/ki/story-004-ereignis-ki-zug-und-takt.md`

---

## Completion Notes

**Completed**: 2026-12-20 (In Review; der Koordinator lässt reviewen und schließt)

**Umsetzung**
- `src/systeme/ki/ki_regeldaten.gd` (`KiRegeldaten`): sieben Zahlenwerte und `ki_heimathaefen` als Ganzzahlen, Kreuzprüfungen mit `deckel_teu`, größter `kapazitaet`, `stau_dauer_s` und Region je Hafen, die als Zahlen hereinkommen. Fehler tragen den Wertnamen.
- `src/welt/lader.gd` und `src/welt/lade_befund.gd`: Abschnitt `ki` nach Fracht und Engpass, `befund.ki_regeldaten`. Fehlen Fracht oder Engpass, ist das `feld_fehlt`. Der Abschnitt bleibt optional.
- `src/systeme/investitionen/investitionen.gd`: neuer Parameter `ersatzhafen`; liegt der Heimathafen eines KI-Besitzers in der Region des Spielers (aus `identitaet_lesen()`), gilt der Ersatzhafen.
- `src/host/host_systeme.gd`: `KI_HEIMATHAEFEN` entfällt, Heimathäfen und Ersatzhafen kommen aus `befund.ki_regeldaten`.
- MVP-Regeldaten: Abschnitt `ki` über `tools/weltdaten/bauen.gd`, Version 10 auf 11 (`abdruecke.json`, `regeldaten_quelle.json`, `regeldaten.json`).

**Belege je AC**
- AC-6: `ki_regeldaten_test.gd` (Tabelle Z.465-474, Grenzwerte) und `ki_regeldaten_laden_test.gd` (Ablehnung in Stufe 2, Abschnitt `ki`, Feldname; `IN-Solo`; alte Regeldaten bleiben gültig).
- AC-7: `test_ac7_mvp_regeldaten_tragen_die_startwerte_der_klasse_a` (acht Klasse-A-Schlüssel, kein `ki_name`, kein `ki_zug_us`, MVP-Datei lädt) und der Smoke-Check. `ki_name` siehe Open Points.
- AC-4: `ki_startzustand_test.gd` (Hafen 5 aus den Regeldaten, Region 3, Linie [5, 6] mit `quelle` 20 971 520, K 20 971 521 an Hafen 5, Zuteilung, E 0, keine Eingriffs-ID, geänderter Heimathafen wirkt). Kasse 10 000 000, Grundsätze und Schlüssel `ki` bauen Wirtschaft, Engpass und KI (investitionen/006, ki/001) und sind hier nicht erneut geprüft.
- AC-5: `test_ac5_spieler_in_der_region_der_ki_gibt_den_ersatzhafen` (Spieler Hafen 6: Region 3, Linie [6, 5]; KI Hafen 1, Region 1, Linie [1, 2], K 20 971 521) und die Gegenprobe ohne Kollision.

**Calls beyond the design**
- Der Ersatzhafen braucht eine Region mit mindestens zwei Häfen (sonst entstünde keine Startlinie).
- Der Ersatz greift in `Investitionen`, nicht in der KI; die KI liest keine Identität (ADR-0005 §7).
- Der Lader steht in `src/welt/`; `host_laden.gd` aus der Dateiliste ist der Spielstand-Ladeweg und blieb unverändert.
- Die fünf Fixtures `tests/fixtures/investitionen-und-netzstile/regeldaten_in*.json` tragen jetzt einen Abschnitt `ki`, weil Tests, die sie über `HostSysteme` bauen, sonst keinen KI-Startzustand mehr hätten (`in_solo`: Ersatzhafen 7).
- `investitionen_eingriffs_ids_test.gd` liest den KI-Heimathafen aus den MVP-Regeldaten; `weltdaten_mvp_bestand_test.gd` erwartet Version 11.
- `ki_testgeruest_kern_test.gd`: `ki_name` darf nicht im Abschnitt stehen.
- Abschluss (Koordinator, 2026-12-20): ohne unabhängiges Review (Limit des Nutzers). Eigene Läufe grün: unit/integration ki, weltdaten, unit/integration investitionen, einstieg, host, unit simulationskern. ki_name (Klasse B) offen, eigene Story nötig (ADR-0004 §5); MVP-Datei trägt deshalb acht Klasse-A-Schlüssel.
