# Story 017: Hinweisband, Verbote und Graustufen

> **Epic**: Zeitraffer, Rückkehr, Logbuch
> **Status**: Complete
> **Layer**: Presentation
> **Type**: Visual/Feel
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-21
> **Last Updated**: 2026-12-23

## Context

**GDD**: `design/gdd/zeitraffer-rueckkehr-logbuch.md` (Regel 20, Interactions Zeile Test-Messung, Visual/Audio Requirements)
**Requirement**: `TR-zeitraffer-008` (Darstellung der Listen); Querschnitt ohne eigenen TR
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*
**UX Spec**: `design/ux/zeitraffer.md` (Status Approved, freigegeben vom Nutzer 2026-12-21, Commit 2e9f30dd; Mockups `design/ux/mockups/zeitraffer-*.png`)

Querschnittsprüfung aller Screens dieses Systems, wenn Lauf, Aufholen, Halbblatt und Logbuch stehen: „nicht gesichert“ zeigt nur das Hinweisband von 17, ohne eigene Pille; kein Bild trägt Prozentzeichen, Tageszähler, Quote oder Serie; alle Glyphen sind in Graustufen unterscheidbar.

**ADR Governing Implementation**: ADR-0007: Darstellung: Lesesichten, Ereignisstrom, Render-on-Demand (§2: Meldungen des Spielstands über dessen Lesesicht)
**ADR Decision Summary**: Meldungen, die dem Spielstand gehören, liest die EO über dessen Lesesicht und zeigt sie im Hinweisband; der Zeitraffer zeigt keine eigene Meldung.
**ADR Version**: ADR-0007 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Graustufen-Aufnahme per Playwright im Web-Build (CSS-Filter auf dem Canvas), nicht im Spielcode.

**Control Manifest Rules (this layer)**:
- Required: Meldungen des Spielstands über dessen Lesesicht (EO).
- Forbidden: Kein Kern-Status über die Spielstand-Lesesicht.

---

## Acceptance Criteria

*From GDD `design/gdd/zeitraffer-rueckkehr-logbuch.md`, scoped to this story:*

- [x] **AC-27** (UI, Regel 20) GIVEN der Spielstand meldet „nicht gesichert“, THEN steht über Halbblatt und Logbuch das Hinweisband „Nicht gesichert“ von 17, und im Kopf von Halbblatt und Logbuch steht keine Pille und kein Zinnober (UX-Spec `spielstand.md`, SP-OQ-5, Entscheidung des Nutzers 2026-12-08).
- [x] **AC-33** (UI, Verbote) GIVEN eine Welt mit 10 Besuchen, WHEN Lauf, Aufholen, Halbblatt und Logbuch aufgenommen werden, THEN zeigt kein Bild ein Prozentzeichen, einen Tageszähler, eine Quote oder eine Serie (Test-Messung AC-23).
- [x] **AC-36** (Visual, Abnahme durch den Lead) GIVEN `zr-graustufen.png` von Rückkehr-Ansicht und Logbuch, THEN sind alle Glyphen ohne Farbe unterscheidbar.

---

## Implementation Notes

- Hinweisband „Nicht gesichert“ gehört der EO (Regel 21) und liegt über Halbblatt und Logbuch; Werte in `src/anzeige/hinweisband_werte.gd`. Prüfen, dass Halbblatt und Logbuch das Band nicht verdecken (Z-Ordnung).
- AC-33 als Text-Scan der sichtbaren Labels je Screen (Playwright: Seitentext bzw. Canvas-Screenshot mit Sichtprüfung); Liste der verbotenen Muster in der Testfixture.
- AC-36: Lead-Sign-off im Beleg.

---

## Out of Scope

- Story 014 und 016: Aufbau von Halbblatt und Logbuch.

---

## Files

- `production/qa/evidence/zr-nicht-gesichert.png`, `production/qa/evidence/zr-graustufen.png` (Belege)
- `production/qa/evidence/story-017-hinweisband-verbote-und-graustufen-evidence.md` (Beleg mit Sign-off)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Visual/Feel
**Required evidence**:
- Visual/Feel: `production/qa/evidence/zr-graustufen.png` + sign-off in `production/qa/evidence/story-017-hinweisband-verbote-und-graustufen-evidence.md`; dazu Screenshots für AC-27 und AC-33

**Status**: [x] Belege liegen vor; Bilder vom Nutzer abgenommen am 2026-12-23 ([Evidence](../../qa/evidence/story-017-hinweisband-verbote-und-graustufen-evidence.md)), auch das vierte Zeichen aus AC-36

---

## Dependencies

- Depends on: UX-Spec Zeitraffer (`design/ux/zeitraffer.md`, Approved); `production/epics/zeitraffer/story-011-lauf-streifen-und-karte-im-lauf.md`, `production/epics/zeitraffer/story-014-rueckkehr-halbblatt-inhalt-und-groesse.md`, `production/epics/zeitraffer/story-016-logbuch-filter-eintragsarten-und-nur-lesen.md`
- Unlocks: None

## Progress Notes (2026-12-22)

- Umgesetzt: Tests `tests/unit/zeitraffer/hinweisband_platz_test.gd` (AC-27, 6), `verbote_test.gd` (AC-33, 6), `glyphen_form_test.gd` (AC-36, 3), Fixtures `tests/fixtures/zeitraffer/verbote_017.gd` und `zr_017_saetze.gd`, Belegszene `tests/web/zeitraffer_beleg_017_szene.gd`; `logbuch_blatt.gd`: `GlyphenFeld.form(art, kante)` als prüfbare Glyphenform (Bogen als Polylinie). Zeitraffer-Suiten 211 Fälle grün; Gegenprobe mit „%“ in der JSON rot.
- Belege in `production/qa/evidence/story-017-hinweisband-verbote-und-graustufen/` (Godot, SubViewport): `zr-nicht-gesichert.png` (echtes Hinweisband von 17 über Halbblatt und Logbuch, ohne Überdeckung), `zr-graustufen.png` (Halbblatt und Logbuch in Graustufen nach Rec. 709); Evidence-Datei `production/qa/evidence/story-017-hinweisband-verbote-und-graustufen-evidence.md` mit leerem Sign-off, Status „wartet auf Abnahme“.
- AC-33 erfüllt (alle Texte beider JSON, gebaute Labels von Halbblatt und Logbuch bei 10 Besuchen, Texte von Lauf und Aufholen; Lauf und Aufholen nur als Text, nicht als Pixel).
- AC-27 teilweise: Platz und Kopf ohne Pille und Zinnober geprüft; offen die Z-Ordnung im echten EO-Baum (Halbblatt und Logbuch dort noch nicht eingehängt). Kein eigener Schalter im Zeitraffer (ADR-0007 §2: der Zeitraffer zeigt keine eigene Meldung).
- AC-36 teilweise: Formtest grün, Beleg vorhanden; offen die Abnahme durch den Lead. Hinweis: die halbe Scheibe (KI) wirkt bei 14 dp wie ein flacher Balken.
- Abweichung: Graustufen per `Image` statt Playwright/CSS; Ablage im Unterordner der Story.

- Nachtrag 2026-12-22: Halbblatt und Logbuch hängt der Host jetzt ein (ade0ac2c), als Kinder des Hosts über der Oberfläche. AC-36 offen: Abnahme durch den Lead.
- Nachtrag 2026-12-22 (später): AC-27 erfüllt. Im echten Host im Web-Testbau (Playwright, 390 × 844) bleibt das Hinweisband „Nicht gesichert“ über Halbblatt und Logbuch sichtbar und wird nicht überdeckt; beide Köpfe zeigen keine Pille und kein Zinnober. Belege: `zr-017-ac27-host-halbblatt-nicht-gesichert-web.png`, `zr-017-ac27-host-logbuch-nicht-gesichert-web.png`.
- 2026-12-23: Status „In Review“. Offen ist nur der Sign-off des Leads zu AC-36 und AC-27.
- 2026-12-23 (später): Sign-off erteilt für AC-27 und für drei der vier Zeichen aus AC-36 ([Evidence](../../qa/evidence/story-017-hinweisband-verbote-und-graustufen-evidence.md)). Die älteren Einträge, die ihn offen nennen, sind damit überholt. Offen bleibt in AC-36 das vierte Zeichen (Hinweis, drei Punkte); es wird dem Nutzer noch vorgelegt.
- 2026-12-23 (danach): AC-36 erfüllt. Der Nutzer hat auch das vierte Zeichen (Hinweis, drei Punkte) abgenommen ([Evidence](../../qa/evidence/story-017-hinweisband-verbote-und-graustufen-evidence.md)). Alle Kriterien sind erfüllt; offen ist nur das Schließen mit `/story-done`.

## Completion Notes
**Completed**: 2026-12-23
**Criteria**: 3/3 passing
**Deviations**: Hinweise: AC-33 ist für Lauf und Aufholen nur als Text geprüft, nicht im Bild. Die Graustufen-Aufnahme für AC-36 entstand per `Image` in der Testszene statt per Playwright mit CSS-Filter.
**Test Evidence**: [Evidence](../../qa/evidence/story-017-hinweisband-verbote-und-graustufen-evidence.md), Sign-off des Nutzers vom 2026-12-23; `tests/unit/zeitraffer/hinweisband_platz_test.gd`, `verbote_test.gd`, `glyphen_form_test.gd`
**Reviewed by**: self, no independent review

## Calls beyond the design
- none beyond the design
