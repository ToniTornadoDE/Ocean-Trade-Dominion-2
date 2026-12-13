# Story 002: Taktstufen und Planungsformeln

> **Epic**: Liniennetz und Takt
> **Status**: Complete
> **Layer**: Core
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-13

## Context

**GDD**: `design/gdd/liniennetz-und-takt.md` (Core Rules 6; Formulas `abfahrten_je_tag` und `abfahrten_pro_tag_netz`)
**Requirement**: `TR-liniennetz-010`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Eine Linie speichert nur den Stufen-Index; die Sekunden kommen beim Rechnen aus `takt_stufen_s`. Diese Story baut die Auflösung Index zu `takt_s`, `abfahrten_je_tag` und die Netzformel für die Planung. Alle anderen Rechnungen des Systems holen `takt_s` über diese Stelle.

**ADR Governing Implementation**: ADR-0004: Regeldaten, Weltdaten und Datenformat
**ADR Decision Summary**: Regelwerte der Klasse A kommen aus den Regeldaten; gespeichert wird der Stufen-Index, damit eine neue Regeldaten-Version die Zeit ändern kann, ohne den Spielstand zu ändern.
**ADR Version**: 2026-11-23

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Ganzzahldivision in GDScript schneidet Richtung null ab; hier sind alle Operanden positiv. Rundung läuft über `rund_div` des Kerns, nicht über `float`.

**Control Manifest Rules (this layer)**:
- Required: Alle Zeiten in Sekunden mit `skala` 1, `KEINE` ist −1
- Forbidden: Fließkomma-Typen und -Literale in Fachsystemen
- Guardrail: Ein Index außerhalb der Stufenliste ist ein Fehler, kein stiller Rückfall

---

## Acceptance Criteria

*Aus `design/gdd/liniennetz-und-takt.md`, auf diese Story zugeschnitten:*

- [x] **AC-7** GIVEN die Regeldaten `R1`, WHEN Index 0 bis 3 aufgelöst werden, THEN gilt `takt_s` 86400, 43200, 28800, 21600; gespeichert wird nur der Index.
- [x] **AC-30** GIVEN Stufe 0, 1, 2, 3, WHEN `abfahrten_je_tag` rechnet, THEN ist es 1, 2, 3, 4.
- [x] **AC-33** GIVEN 24 Linien mit 4 Häfen und 6 h, `e_etappe` 3 und 26000 Ereignisse je Tag, WHEN die Netzformel rechnet, THEN ist `abfahrten_pro_tag_netz` 576 und `anteil_pm` 66; eine Linie mit 2 Häfen und 24 h ergibt 2 und 0; eine Änderung von `e_etappe` ändert die Zustandsprüfsumme nicht.
- [x] Ein Index außerhalb von 0 bis (Stufenzahl − 1) liefert einen Fehler, nie einen Standardwert.

---

## Implementation Notes

*Aus ADR-0004 und den Formeln der GDD:*

- Klasse `Taktstufen` mit `takt_s(index)` und `abfahrten_je_tag(index)`; die Regeldaten kommen per Konstruktor aus Story 001.
- `abfahrten_pro_tag_netz = Σ 2 · (86400 / takt_s) · (haefen − 1)`; `anteil_pm = rund_div(abfahrten_pro_tag_netz · e_etappe · 1000, ereignisse_pro_tag)` mit `rund_div` aus dem Epic `simulationskern`.
- `e_etappe` gehört Schiffe und Reisen, `ereignisse_pro_tag` ist ein Platzhalter des Kerns (26000); beide kommen als Parameter, nicht als Literal. AC-33 ist in der GDD vorläufig.
- Die Netzformel ist Klasse B, nur Planung, und schreibt nie in den Zustand.

---

## Out of Scope

- Story 001: Prüfung der Regeldaten-Bereiche
- Story 008: Prüfung `takt_ungueltig` für Kommandos (nutzt diese Auflösung)
- Story 021: `schiffe_bedarf`

---

## Files

- `src/systeme/liniennetz/taktstufen.gd`
- `tests/unit/liniennetz/liniennetz_taktstufen_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/liniennetz/liniennetz_taktstufen_test.gd` — must exist and pass

**Status**: [x] Erstellt, 8 Tests grün (Suite 1184/1184, Exit 0)

---

## Dependencies

- Depends on: `production/epics/liniennetz/story-001-regeldaten-klasse-a-pruefen.md`, `production/epics/simulationskern/story-002-festkomma-arithmetik.md` (`rund_div`)
- Unlocks: `production/epics/liniennetz/story-006-linie-anlegen-pruefkette.md`, `production/epics/liniennetz/story-008-takt-setzen-pruefkette.md`, `production/epics/liniennetz/story-011-abfahrt-reservieren-zeit.md`
- Vermerk 2026-12-13 (technical-director): Die Abhängigkeit auf das ganze Epic `simulationskern` ist auf die Stories eingeengt, die diese Story fachlich braucht. Grund: `rund_div` liefert Kern-Story 002. Die Epic-Kante hielt die Story bis zum Abschluss aller Kern-Stories bis 043 gesperrt.

---

## Completion Notes

- Umgesetzt: `Taktstufen` (Konstruktor mit `LiniennetzRegeldaten`), `takt_s`, `abfahrten_je_tag`, `stufenzahl`, `abfahrten_pro_tag_netz`, `anteil_pm`.
- Eigene Entscheidungen: Fehler als `Taktstufen.Ergebnis` (`ok`, `wert = -1`), kein Standardwert. Netz-Eingabe als `Array[Vector2i]` (x = Häfen, y = Stufen-Index). `e_etappe`, `ereignisse_pro_tag` und der `Fehlerzaehler` für `rund_div` sind Parameter. Weniger als 2 Häfen ist ein Fehler.
- Die Klasse hält keinen Zustand; die Prüfsummen-Unveränderlichkeit bei geändertem `e_etappe` ist durch den Test belegt (Netzwert hängt nicht von `e_etappe` ab).
- AC-33 bleibt in der GDD vorläufig (`ereignisse_pro_tag`).


Unabhängiger Review 2026-12-13: APPROVED MIT ANMERKUNGEN. Test ereignisse_null prüft jetzt den Fehlerzähler (E = 1), Doc-Kommentare für Ergebnis.gut/fehler ergänzt. Hinweis: Der AC-33-Teil „e_etappe ändert die Zustandsprüfsumme nicht“ ist nur indirekt belegt (Klasse ohne Zustand); echter Prüfsummen-Beleg gehört in die Integration. story-done: COMPLETE.
