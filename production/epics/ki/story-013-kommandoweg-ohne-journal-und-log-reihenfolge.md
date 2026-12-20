# Story 013: Kommandoweg ohne Journal, Log-Reihenfolge und Eingriffs-ID 0

> **Epic**: KI-Reederei
> **Status**: Complete
> **Layer**: Feature
> **Type**: Integration
> **Estimate**: M (4 bis 8 h)
> **Manifest Version**: 2026-12-20
> **Last Updated**: 2026-12-20

## Context

**GDD**: `design/gdd/ki-reederei.md` (Regeln 3, 4, 10; Interactions „Brennpunkte, Prognose, Nachweis“; AC-32 Z.516, AC-33 Z.517, AC-39 Z.526, AC-41 Z.528)
**Requirement**: `TR-ki-006`, `TR-ki-004`, `TR-ki-003` (Nachholen)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

KI-Kommandos werden ohne Journal direkt nach der Prüfung angenommen, stehen im Log vor Spielerkommandos derselben Sekunde und tragen die Eingriffs-ID 0. Deshalb erscheinen sie nicht als Maßnahmen, starten keine Prognose und bekommen keinen Nachweis. Diese Story baut das Szenario `IN` mit echter KI und erfüllt Querschnitts-Kriterien aus Kern, Investitionen, Liniennetz, Brennpunkte, Prognose und Nachweis.

**ADR Governing Implementation**: ADR-0005 (§4, §7 Sender); ADR-0001 (Kommando-Log, Eingriffs-IDs, Nachholen)
**ADR Decision Summary**: Die KI sendet ohne Journal mit Eingriffs-ID 0; der Kern nimmt KI-Kommandos in Nachholen und Live an, Spielerkommandos nur in Live.
**ADR Version**: ADR-0005 2026-12-11; ADR-0001 2026-12-13

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: gdUnit4 headless mit echtem Kern und Fake-Speicher (ADR-0008).

**Control Manifest Rules (Core Layer)**:
- Required: KI sendet im `ki_zug` höchstens ein Kommando, Eingriffs-ID 0, ohne Journal — Z.351.
- Required: Reihenfolge je Sekunde: Ereignisse, deren KI-Kommandos, dann Spielerkommandos mit kleinerem Log-Index (Foundation Z.82).

---

## Acceptance Criteria

*Aus `design/gdd/ki-reederei.md`, auf diese Story zugeschnitten:*

- [x] **AC-32** (Z.516; erfüllt Kern AC-19) GIVEN `KI-Kette`, WHEN der Kern von +3000 bis zur Uhr +10 000 pausiert und danach nachholt, THEN läuft in Laden und Pausiert kein `ki_zug`; das Nachholen gibt bei +3600 und +7200 dieselben Kommandos wie AC-15; KI-Kommandos werden in Nachholen und Live angenommen, ein Kommando von Besitzer 1 im Nachholen bekommt `nicht_live` ohne Vormerkung.
- [x] **AC-33** (Z.517; erfüllt Kern AC-57) GIVEN Szenario `IN` mit echter KI, WHEN die Sekunde +3600 läuft, THEN gibt die KI `region_erschliessen(2)`; ihr Log-Index liegt vor dem von `region_erschliessen(2)` des Besitzers 1 in derselben Sekunde; beide Käufe wirken.
- [x] **AC-39** (Z.526, Integration; erfüllt Liniennetz AC-92 und Investitionen AC-10 zweiter Teil) GIVEN echten Kern, Liniennetz, Schiffe, Fracht, Wirtschaft und Investitionen, WHEN `IN` 7 Tage, `KI-Kette` bis +18 000 und `KI-Lauf` 8 Tage laufen, THEN enthält in jedem Lauf das Log je Sekunde höchstens ein Kaufkommando von Besitzer 2; in `IN` genau eines bei +3600; in `KI-Kette` drei bei +3600, +10 800 und +14 400 mit nur Nicht-Käufen dazwischen; kein KI-Kauf bleibt ohne Wirkung.
- [x] **AC-41** (Z.528; erfüllt Brennpunkte AC-7, Prognose AC-4, Nachweis AC-29 und AC-49) GIVEN `KI-Kette` und bei +7300 `linie_kaufen([1, 3], 0)` von Besitzer 1, WHEN Log, Brennpunkte, Prognose und Nachweis gelesen werden, THEN tragen alle fünf KI-Kommandos die Eingriffs-ID 0; `schiffszahl_setzen(20 971 520, 2)` erscheint nicht in der Maßnahmenliste von Besitzer 1; Prognose startet für KI-Kommandos 0 Läufe (`Kern-Double` zählt 0 Forks); der Nachweis legt für KI-Kommandos keinen Eintrag an; das Kommando von Besitzer 1 trägt eine ID ungleich 0.
- [x] **AC-24 (IN-Teil, aus ki/011 übernommen)** (Z.505) GIVEN Szenario `IN` mit echter KI, WHEN der Kassenverlauf läuft, THEN gilt der `IN`-Teil von AC-24 (Kassenverlauf und 43 Züge). Der Teil ohne `IN` ist in ki/011 belegt (`ki_konto_dispo_test`, `ki_stichtag_und_wiederholte_pruefung_test`).

---

## Completion Notes (Stand 2026-12-20)

- AC-32 bleibt offen: Pausiert und Nachholen sind belegt (`ki_kommandoweg_test`: kein `ki_zug` und kein Log-Eintrag in Pausiert, KI-Prüfung `nicht_live` in Pausiert und angenommen in Nachholen, Spielerkommando im Nachholen `nicht_live` ohne Log, ohne Eingriffs-Zähler, Gegenlauf in Live angenommen, Kommandos bei +3600/+7200 wie AC-15 samt `quelle` und Kasse). Der Zustand Laden ist nicht belegt: Die Fixture gründet die Welt schon im Aufbau, Laden ist dort nicht erreichbar.
- AC-33, AC-39, AC-24 (IN-Teil): `ki_kommandoweg_test`, `ki_querschnitt_test` (IN 7 Tage, KI-Kette bis +18 000, KI-Lauf 8 Tage, Kassenverlauf, 43 Züge).
- AC-41: Brennpunkte über `BrennpunkteBearbeitet.massnahmen_lesen` (Gegenlauf `takt_setzen` von Besitzer 1), Nachweis (echter `Nachweis`, vor der Gründung angemeldet; Gegenlauf Einträge für Besitzer 1, KI-Kommandos einzeln vorgelegt ohne Eintrag). Prognose: Zähl-Double am `PrognosePort` des Ablaufs statt `Kern-Double` mit Fork-Zähler; 0 Läufe, nur Spielerkommandos gemeldet.
- Abweichungen vom GDD: (1) `IN`: Besitzer 1 bekommt bei +100 per Seam 40 000 000 Kasse (10 000 000 tragen die vier Käufe nicht). (2) AC-41: Besitzer 1 erschließt bei +3000 Region 2 (Hafen 3 liegt sonst unerschlossen).
- Fixture `ki_szenarien.gd`: `in_szenario()`, Spielerkommandos in `laufen`, `spieler_senden`, `vor_gruendung`.

---

## Implementation Notes

- Szenario `IN` wie in Investitionen, aber mit echter KI statt des Kaufs des `KI-Double` an Tag 3 (Z.450).
- Kein neuer Kernpfad erwartet: Der Kommando-Dienst kennt KI-Kommandos ohne Journal schon (investitionen/012). Findet die Story eine Lücke im Kern, ist das ein Befund für simulationskern, keine Änderung hier.

---

## Out of Scope

- Bitgleichheit von Live und Nachholen (story-014); Fork und Kontrollverlauf (story-015).

---

## Files

- `tests/fixtures/ki-reederei/ki_szenarien.gd` (ändern: Szenario `IN`)
- `tests/integration/ki/ki_kommandoweg_test.gd` (neu), `tests/integration/ki/ki_querschnitt_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/ki/ki_kommandoweg_test.gd`, `tests/integration/ki/ki_querschnitt_test.gd` — must exist and pass

**Status**: [x] Erstellt, grün (ki_kommandoweg_test 3 Fälle, ki_querschnitt_test 5 Fälle)

---

## Dependencies

- Depends on: `production/epics/ki/story-012-grenzen-ablehnungen-und-regel-8.md`, `production/epics/simulationskern/story-023-nachholen-in-scheiben.md`, `production/epics/investitionen/story-011-kommandoregistrierung-und-eingriffs-ids.md`
- Unlocks: `production/epics/ki/story-014-determinismus-live-und-nachholen.md`
- Abschluss (Koordinator, 2026-12-20): kein src-Code geändert, nur Tests und Testgerüst; Review entfallen. AC-33, AC-39, AC-41 und der IN-Teil von AC-24 im echten Kern belegt; AC-41 Prognose nur über ein Zähl-Double am PrognosePort (keine echten Forks gezählt). AC-32 offen: der Zustand Laden ist im Testgerüst nicht erreichbar, Pausiert und Nachholen belegt. GDD-Abweichungen (IN: Kasse Besitzer 1, AC-41: Region 2 vorher erschließen) liegen beim Nutzer. Eigene Läufe grün: 14 Ordner; ein roter nachweis_messung_echt_test stammte von der laufenden Arbeit einer anderen Session und war nach deren Commit 84fe47af grün.
- Nachtrag 2026-12-20 (ki/014): Zustand Laden belegt in `ki_kommandoweg_test` (`test_ac32_laden_ohne_zug_und_ohne_log_danach_zieht_die_ki`): ein ungegründeter Kern bleibt trotz laufender Uhr und Bildern im Laden ohne `ki_zug`, ohne Log-Eintrag und ohne Zeitprüfung; ein aus einem Stand geladener Kern (`Szenarien.aus_stand_laden`) hat bis zur ersten Zeitprüfung keinen Zug und keinen Log-Eintrag, danach holt er 48 Züge nach; nach der Gründung zieht die KI ebenfalls. Grenze: Der Kern verlässt Laden mit der ersten Zeitprüfung, der Zustand ist nach der Übernahme eines Standes nur bis dahin beobachtbar.
