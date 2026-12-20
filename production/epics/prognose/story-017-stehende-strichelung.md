# Story 017: Stehende Strichelung (strich_m)

> **Epic**: Prognose
> **Status**: Complete
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16 (geprüft gegen 2026-12-20)
> **Last Updated**: 2026-12-19 (angelegt mit /create-stories, Review lean); 2026-12-20 umgesetzt, In Review

## Context

**GDD**: `design/gdd/prognose.md` (Regel 14; Formel `strich_m`; AC-48, AC-51; Audio-Teil von AC-45)
**Requirement**: `TR-prognose-013`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Bei Maßnahmen mit eigenem Nachweis meldet die Prognose der Karte eine stehende Strichelung. Sie zeigt die Stufe am Messpunkt `strich_m`, dem spätesten erreichten Messpunkt, der höchstens so lang ist wie die Spielzeit seit der Annahme (nach dem Fensterende nur bis zu dessen Ende). Endet der Abschluss unvollständig, entfällt die Strichelung, auch nach dem Laden. Gezeichnet wird sie im Presentation-Epic der Karte.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§3 und §7, Lesesicht der Prognose für die Karte); ADR-0006: Prognose- und Nachweis-Pipeline (§2)
**ADR Decision Summary**: Die Karte liest die Lesesicht der Prognose; berechnete Lesesichten sind reine Funktionen ohne Wirkung auf Zustand, Zähler oder Fehlerzähler.
**ADR Version**: 2026-12-11 (ADR-0005); 2026-12-11 (ADR-0006)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: keine Engine-API über GDScript hinaus.

**Control Manifest Rules (Feature)**:
- Required: Rückmeldung nur über die Lesesicht der Prognose.
- Forbidden: Die Prognose schreibt nie in Log, Journal oder Ereignisstrom.

---

## Acceptance Criteria

- [ ] **AC-1 strich_m (GDD AC-51).** Bei einem vollständigen Abschluss mit den Stufen −3, −2, +2, +3, +3 und Annahme bei t_i meldet die Prognose bei t_i + 1 800 keinen Strich, bei t_i + 3 600 −3, bei t_i + 36 000 −2 und bei t_i + 172 800 +3. Endet das Nachweis-Fenster bei t_i + 36 000, meldet sie bei t_i + 172 800 weiter −2 (`sp` des Nachweises). Liegt die Annahme 1 800 s vor dem Fensterende, meldet sie vorher keinen Strich und danach −3, sobald Messpunkt 1 h in der Ablage liegt.
- [ ] **AC-2 Entfällt bei Pausiert (GDD AC-48).** Hat ein Abschluss mit eigenem Nachweis Messpunkt 1 h mit Stufe −3 erreicht, ist seit der Annahme 1 h vergangen und hat der `Karte-Double` die Strichelung gemeldet bekommen, dann endet der Abschluss bei Pausiert als „Abgelegt unvollständig“ mit r = 1, und der `Karte-Double` erhält die Meldung, dass die Strichelung entfällt. Nach Sichern und Laden über den `Spielstand-Double` meldet die Prognose für diesen Eintrag keine Strichelung.
- [ ] **AC-3 Kein Strich ohne Abschluss (GDD AC-33, AC-34 und AC-50, je Strichteil).** Ein Eintrag „ohne eigenen Nachweis“ meldet keine Strichelung. Wird eine Maßnahme mit eigenem Nachweis bei r = 0 bestätigt, meldet die Prognose den Strich erst, wenn Messpunkt 1 h erreicht ist. Ein durch Überlauf von `abschluesse_max` beendeter Abschluss meldet keine Strichelung.
- [ ] **AC-4 Ohne Ton (GDD AC-45, Audio-Teil).** Während Lauf, Nachreifen und Bestätigen registriert der `Audio-Double` 0 Wiedergaben.

---

## Implementation Notes

- `strich_m = max{ m ∈ messpunkte_s : m erreicht, m ≤ min(t, t_ende) − t_i }`; ohne solchen Messpunkt gilt nach dem Fensterende der erste Messpunkt, sobald er in der Ablage liegt.
- `t_i` und `t_ende` kommen vom Nachweis (Interactions with Other Systems); bis zum Nachweis-Epic liefert der Test sie.
- Stufe 0 meldet keinen Strich (GDD Edge Case; Story 018 prüft das am fertigen Lauf).
- Prognose OQ-11 (`audio-director` bestätigt, dass die Prognose keine Töne hat) ist offen; AC-4 prüft nur, dass das Modul keine Wiedergabe auslöst.

---

## Out of Scope

- Zeichnen, Muster, Farben und Sprünge ohne Tween (GDD AC-44, AC-45 Darstellungsteil): Presentation-Epic Karte und Netzdarstellung

---

## Files

- `src/systeme/prognose/prognose_lesesicht.gd` (Klasse `Strich`, `striche`, `strich()`, `mit_strichen()`)
- `src/systeme/prognose/formeln/strich_m.gd` (neu)
- `src/systeme/prognose/prognose_strich_quelle.gd` (neu: Eingabe t, t_i, t_ende bis zum Nachweis-Epic)
- `src/systeme/prognose/prognose.gd` (`strich_quelle_verdrahten`, `lesesicht()` mit Strichen)
- `tests/unit/prognose/prognose_strichelung_test.gd` (neu)
- `tests/support/prognose/karte_double.gd` (neu)
- `tests/unit/prognose/prognose_lohnt_ab_lesesicht_test.gd` (Feldliste um `striche`)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/prognose/prognose_strichelung_test.gd` — must exist and pass

**Status**: [x] Erstellt, 17 Fälle grün (2026-12-20)

---

## Dependencies

- Depends on: `production/epics/prognose/story-014-abschluesse-begrenzen-verwerfen.md`, `production/epics/prognose/story-016-ablage-im-spielstand.md`
- Wartet auf (ohne Story, nicht blockierend): `t_i` und `t_ende` aus dem Nachweis-Epic (bis dahin im Test gesetzt)
- Unlocks: `production/epics/prognose/story-018-gleiche-forks-ungueltiger-messpunkt.md`

---

## Completion Notes

- AC-1: `test_ac1_*` (3 Fälle) und `test_formel_*` (2). AC-2: `test_ac2_pausiert_*`, `test_geladener_*`, `test_rueckfall_*`. AC-3: `test_ac3_*` (3). AC-4: `test_ac4_ohne_ton_*`.
- Entscheidung: Die Strichelung kommt als `PrognoseLesesicht.striche` (Manifest: Rückmeldung nur über die Lesesicht). „Entfällt“ heißt: der Eintrag fehlt in der nächsten Sicht; der `Karte-Double` leitet die Meldung aus dem Unterschied ab.
- Entscheidung: `t`, `t_i` und `t_ende` kommen über `PrognoseStrichQuelle` (Host oder Nachweis liefert später; im Test eine Ableitung). Kein Eintrag in der Ablage dafür.
- Entscheidung: Die Stufe an `strich_m` wird aus `delta` und `erl(Basis)` des Ablage-Eintrags neu gerechnet (Eintrag hält nur die späteste Stufe), mit eigenem Fehlerzähler, damit die Sicht ohne Wirkung bleibt und nach dem Laden stimmt.
- Strich steht nur, wenn der Eintrag einen eigenen Nachweis hat und der Abschluss läuft oder vollständig endete.
- AC-4 prüft nur, dass das Modul keinen Weg zu einem Ton hat (Prognose OQ-11 bleibt offen).
- Stufe an `strich_m`: Der späteste erreichte Messpunkt nimmt die gespeicherte Stufe des Eintrags. Frühere Messpunkte werden aus `delta`, `erl(Basis)`, den Schwellen und `bk_min` neu gerechnet. Beides ist je Welt konstant (`host_start._prognose_verdrahten`, Z. 71 und 79, einmal beim Start). Die Neurechnung stimmt mit der Lauf-Stufe überein, solange Regeldaten und `bk_min` der Welt unverändert sind; ein Versionswechsel der Regeldaten zwischen Speichern und Laden kann sie verschieben. Ist `bk_min` noch nicht gesetzt (nach dem Laden, vor `bk_min_setzen`), steht für frühere Messpunkte kein Strich; kein stiller Rückfall. Das Ablage-Format bleibt unverändert (Entscheidung des Koordinators).
- Offen: Flag `ungueltig` (Story 018) unterdrückt den Strich noch nicht.
- Abschluss (Koordinator, 2026-12-20): Unabhängiges Review CHANGES REQUESTED (Neuberechnung der Stufe mit Live-bk_min; Lösung ohne Formatwechsel: späteste Stufe gespeichert, frühere nur bei gesetztem bk_min, Gleichheit je Messpunkt belegt; Lesen ohne Warnung; Integrationstest mit echtem Lauf); behoben. Volle Suite (suite-10), Prognose-Suiten im Nachlauf grün. Verdrahtung der Strichquelle folgt im Nachweis-Epic.
