# Story 017: Stehende Strichelung (strich_m)

> **Epic**: Prognose
> **Status**: Ready
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: 2026-12-19 (angelegt mit /create-stories, Review lean)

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

- `src/systeme/prognose/prognose_lesesicht.gd`
- `src/systeme/prognose/formeln/strich_m.gd` (neu)
- `tests/unit/prognose/prognose_strichelung_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/prognose/prognose_strichelung_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/prognose/story-014-abschluesse-begrenzen-verwerfen.md`, `production/epics/prognose/story-016-ablage-im-spielstand.md`
- Wartet auf (ohne Story, nicht blockierend): `t_i` und `t_ende` aus dem Nachweis-Epic (bis dahin im Test gesetzt)
- Unlocks: `production/epics/prognose/story-018-gleiche-forks-ungueltiger-messpunkt.md`
