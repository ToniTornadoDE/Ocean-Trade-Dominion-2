# Story 017: Speichern, Laden und Migration des Abschnitts `ki`

> **Epic**: KI-Reederei
> **Status**: Complete
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-20
> **Last Updated**: 2026-12-21

## Context

**GDD**: `design/gdd/ki-reederei.md` (Regel 11; Edge Case „Spielstand ohne Schlüssel `ki`“; AC-43 Z.530)
**Requirement**: `TR-ki-007`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Der Abschnitt `ki` v1 hält nur `grundsatz_seit` je Besitzer und gehört zur Prüfsumme. Fehlt der Schlüssel, setzt die Migration den Startzustand (0); fehlt der Welt auch das KI-Konto, bleibt sie ohne KI. Eine KI wird nie nachträglich angelegt. Format und Rundlauf stehen seit story-001; hier geht es um den Lauf über Speichern und Laden hinweg und um die Migration.

**ADR Governing Implementation**: ADR-0002: Spielstand und Speicher-Port (§8 fehlender Abschnitt mit vorgesehener Migration)
**ADR Decision Summary**: Ein fehlender Abschnitt mit vorgesehener Migration wird beim Laden auf den Startzustand gesetzt; Abschnitte gehören zur Prüfsumme.
**ADR Version**: ADR-0002 2026-12-20

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Speichern über den Fake-Speicher (ADR-0008); Format `LWSS`; keine Engine-Serialisierung (`var_to_bytes`) für Abschnitte.

**Control Manifest Rules (Core Layer)**:
- Forbidden: nie eine KI nachträglich anlegen, wenn einer Welt das KI-Konto fehlt — Z.414.

---

## Acceptance Criteria

*Aus `design/gdd/ki-reederei.md`, auf diese Story zugeschnitten:*

- [x] **AC-43 (a)** (Z.530) GIVEN den Lauf aus AC-20, WHEN er bei +60 000 gespeichert, geladen und fortgesetzt wird, THEN enthält der Schlüssel `ki` v1 `grundsatz_seit` (Bei Stau 1 794 121 200, Beim Laden 0), die Rücknahme kommt genau bei +111 600 und P ist gleich wie im ungeteilten Lauf.
- [x] **AC-43 (b)** (Z.530) GIVEN denselben Spielstand ohne Schlüssel `ki`, WHEN er geladen wird, THEN setzt die Migration 0, und schon der erste Zug nach dem Laden nimmt `kurz_laden` zurück.
- [x] **AC-43 (c)** (Z.530) GIVEN eine Welt ohne KI-Konto, WHEN der Kern 24 h rechnet, THEN wird kein `ki_zug` geplant und kein Besitzer 2 entsteht.

---

## Implementation Notes

- Migrationseintrag „fehlender Abschnitt `ki` → Startzustand“ im Spielstand-Lader (`src/spielstand/abschnitt_migration.gd`).
- „Ohne KI-Konto“: die Hülle aus story-001 nimmt die Besitzerliste der Gründung; leere Liste → kein Ereignis.

---

## Out of Scope

- Rundlauf und Format v1 (story-001, erledigt).

---

## Files

Geändert (Stand 2026-12-21): `src/systeme/ki/ki_reederei.gd`, `src/spielstand/abschnitt_migration.gd`, `src/host/host_laden.gd`,
`tests/fixtures/ki-reederei/ki_szenarien.gd`; neu `tests/integration/ki/ki_speichern_laden_test.gd`. Plan wie ursprünglich:

- `src/spielstand/abschnitt_migration.gd` (ändern: Migration `ki`)
- `src/systeme/ki/ki_reederei.gd` (ändern, falls nötig: keine Planung ohne KI-Besitzer)
- `tests/integration/ki/ki_speichern_laden_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/integration/ki/ki_speichern_laden_test.gd` — must exist and pass

**Status**: [x] `tests/integration/ki/ki_speichern_laden_test.gd` (7 Fälle) grün

---

## Dependencies

- Depends on: `production/epics/ki/story-010-s5-takt-s2-grundsaetze-s3-kai.md`, `production/epics/ki/story-001-modulhuelle-abschnitt-und-startzustand.md`, `production/epics/spielstand/story-006-lwss-kopf-abschnitte.md`
- Unlocks: `production/epics/ki/story-018-budget-ki-zug-us-und-aufrufgrenzen.md`

---

## Completion Notes

- Die Migration sitzt in `HostLaden.ModulAbschnitt` (`src/host/host_laden.gd`): vorher erbte es `false`, jeder Platz ohne `ki` scheiterte.
  Nur die KI sieht einen Startzustand vor; jedes andere System scheitert ohne Abschnitt weiter (Gegenlauf `identitaet`).
- Neu: `KiReederei.startzustand_vorgesehen` und `startzustand_werte(konto_besitzer)`; `Fachabschnitt.startzustand_mit(abschnitte)`
  (Standard `startzustand()`), das `AbschnittMigration` mit einer Kopie der migrierten Abschnitte ruft. `null` heißt: Migration scheitert.
- Das Konto liest `Wirtschaft.besitzer_aus_abschnitt(werte, version)` (statisch, additiv in `wirtschaft.gd`, `_konto_lesen` ist jetzt
  statisch; Unit-Test `tests/unit/wirtschaft/wirtschaft_besitzer_aus_abschnitt_test.gd`). Fail-closed: fehlt `wirtschaft`, ist sie unlesbar oder gibt es
  kein Wirtschaftsmodul, liefert `startzustand_mit` `null`; nur "kein Konto 2" ergibt `[0]`. `startzustand()` der KI ist `null`.
- AC-43 (c) Ende-zu-Ende: Welt ohne KI gegründet (Fixture-Flag `ohne_ki_konto`, ehrlich kommentiert: die Besitzerliste von Wirtschaft und
  Investitionen baut der Host fest), Platz ohne `ki` und ohne Konto 2 in `wirtschaft`, geladen, 24 h: 0 `ki_zug`, `besitzer()` leer, KI-Fehlerzähler 0.
  Der Kern-Zähler E steigt dabei um 1 (vermutlich der geladene Termin des entfernten Kontos 2 in Wirtschaft; nicht untersucht, nicht Sache der KI).
- Fremde Dateien (mit Grund): `host_laden.gd`, `abschnitt_migration.gd` (Hook), `wirtschaft.gd` (Lesefunktion, freigegeben), Fixture `ki_szenarien.gd`.
- Auffälligkeit: `fehler_wert` ist im KI-Lauf auch ohne Speichern 1 (Vorbestand); der Test vergleicht daher mit dem ungeteilten Lauf.
- Abschluss (Koordinator, 2026-12-21): Review (cavecrew-reviewer): 0 blocker, 4 major, 4 minor; behoben außer Minor 8 (schwacher Zusatz-Gegenlauf, bleibt). Wirtschaft liefert die Konten-Besitzer über die statische Lesefunktion besitzer_aus_abschnitt; ein kaputter oder fehlender Abschnitt wirtschaft lässt die Migration scheitern. AC-43 a bis c im echten Ladeweg belegt, c Ende-zu-Ende mit einer ohne KI gegründeten Welt. Offen: Kern-E steigt im KI-Lauf um 1 (Ursache ungeklärt, eigene Folgearbeit). Eigene Läufe vollständig grün (13 Ordner, alle Suiten gezählt) plus tests/unit/wirtschaft und die beiden langen Wirtschaft-Nachhol-Tests.
