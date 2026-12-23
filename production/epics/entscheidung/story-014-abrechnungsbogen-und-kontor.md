# Story 014: Abrechnungsbogen und Kontor

> **Epic**: Entscheidungs-Oberfläche
> **Status**: In Review
> **Layer**: Presentation
> **Type**: UI
> **Estimate**: M
> **Manifest Version**: 2026-12-21
> **Last Updated**: 2026-12-21 (angelegt, `/create-stories entscheidung`)

## Context

**GDD**: `design/gdd/entscheidungs-oberflaeche.md` (Regel 8 Kontor und Abrechnungsbogen, Regel 22); übernommen aus `design/gdd/wirtschaft-und-abrechnung.md` AC-48, AC-51, AC-52, AC-56 (Epic Wirtschaft)
**Requirement**: `TR-oberflaeche-006`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Inhalt von Kontor und Abrechnungsbogen aus der Lesesicht von Wirtschaft: Kasse, Saldo seit dem letzten Besuch, nächster Stichtag, Posten, Periodenverlauf, Dispo-Band, Einträge und Kaufziele mit „reicht“ oder „fehlen …“.

**ADR Governing Implementation**: ADR-0007: Darstellung (§1, §2)
**ADR Decision Summary**: Inhalte nur aus Lesesichten; Wortlaute gehören Wirtschaft.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Balken des Periodenverlaufs mit `draw_rect` im Compatibility-Renderer prüfen.

**Control Manifest Rules (this layer)**:
- Required: Hausfarbe nur über `identitaet_lesen().hausfarbe_hex` (Kopf des Bogens).
- Forbidden: Zinnober im Bogen außer als zitierte Marke.
- Guardrail: Schaltflächen und Chips im unteren Drittel; keine Nachkommastellen.

---

## Acceptance Criteria

- [ ] **Wirtschaft AC-48** (UI) **GIVEN** den Zustand aus AC-20 nach dem Stichtag +64 800 und `neu_ab_s` = 30 000 mit `kasse_neu_ab` 13 600 000 (Zeitraffer Regel 18a), **WHEN** der Spieler bei +70 000 öffnet, **THEN** erscheint der Abrechnungsbogen von selbst. Er zeigt die Kasse sofort als 141 002, ohne Hochzählen, und daneben den Saldo seit dem letzten Besuch + 5 002; den nächsten Stichtag 06:00; Erlöse 11 660 mit 158 TEU, Betrieb 4 000 mit 1 Schiff, Zinsen 360, Tilgung 2 298 und offene Schuld 33 702; den Verlauf der gehaltenen Perioden (positive als gefüllte Petrol-Balken nach oben, negative als Umriss nach unten); unter `daumen_oben` die Einträge „Investieren“, „Kredit“ und „Tilgen“ und die Knopfzeile mit nur „Weiter“ (KO7, KO8, KO11).
- [ ] **Wirtschaft AC-51** (UI) **GIVEN** `kasse` −101 000 (AC-26), **WHEN** der Bogen offen ist und danach das Kontor, **THEN** zeigt das Dispo-Band (Umriss-Band mit Icon und Satz in Petrol, KO6) wörtlich „Kasse unter null. Schiffe fahren weiter, Käufe warten, bis die Kasse wieder reicht.“; die Kasse steht als −1 010 mit echtem Minuszeichen; der Screenshot enthält keinen Pixel im Zinnober-Ton der Art Bible; der Eintrag „Investieren“ nennt den Grund in der Unterzeile, die Käufe im Investieren-Blatt sind gesperrt (KO7, KO8, KO11); im Kontor steht derselbe Satz im Umriss-Band in Knochenweiß.
- [ ] **Wirtschaft AC-52** (UI) **GIVEN** `kasse` 10 000 000, **WHEN** die Kaufziele K und H sichtbar sind, **THEN** zeigt K „reicht“ und H gedimmt „fehlen 140 000“ in der Unterzeile, beides vor dem Tippen (IV5).
- [ ] **Wirtschaft AC-56** (UI) **GIVEN** den Bogen bei 390 × 844 Hochformat, **WHEN** er mit einer Hand bedient wird, **THEN** liegen alle Schaltflächen und Chips im unteren Drittel, und kein Betrag zeigt Nachkommastellen. Die Rundung prüft der Fall 322 222 roh, angezeigt als 3 222.

---

## Implementation Notes

- „Erscheint von selbst“ kommt aus der Folge (Story 010); diese Story baut den Inhalt.
- `neu_ab_s` und `kasse_neu_ab` liefert Zeitraffer, Rückkehr, Logbuch als Lesung (Besuchsgrenze).
- Der Bogen in der Folge hat nur „Weiter“; aus dem Kontor (Ebene 2) ohne Knopfzeile.

---

## Out of Scope

- Story 010: Reihenfolge der Folge, Dispo-Band-Ort (AC-25)
- Story 024: Visual-Beleg `eo-bogen.png` mit Sign-off (AC-37)

---

## Files

- `src/anzeige/oberflaeche/abrechnungsbogen.gd` (neu), `src/anzeige/oberflaeche/kontor.gd` (neu)
- `tests/unit/entscheidungs_oberflaeche/bogen_kontor_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: UI
**Required evidence**: Screenshots `wa-bogen.png`, `wa-dispo-bogen.png`, `wa-dispo-kontor.png`, `wa-kaufziele.png` in `production/qa/evidence/`; dazu der Unit-Test oben für Beträge und Rundung.

**Status**: [ ] Teilweise, 2026-12-23: `wa-dispo-bogen.png`, `wa-dispo-kontor.png`; für `wa-bogen` steht `eo-bogen-rueckkehr-390-2026-12-23.png`. Das Dispo-Band trägt jetzt Umriss und Zeichen „!“, auch im Bogen (AC-51). Offen: `wa-kaufziele.png`, wartet auf die Entscheidung zu AC-52 („reicht“: GDD und UX-Spec widersprechen sich). Protokoll: `production/qa/evidence/eo-belege-2026-12-23.md`.

---

## Dependencies

- Depends on: `production/epics/entscheidung/story-010-folge-nach-dem-zeitraffer.md`
- Unlocks: `production/epics/entscheidung/story-024-beleg-bogen-hafenwahl-kaeufe.md`


## Stand 2026-12-21 (vor `/story-done`)
- Umgesetzt: `src/anzeige/oberflaeche/abrechnungsbogen.gd`, `kontor.gd`, `assets/data/darstellung/abrechnungsbogen.json`, `tests/unit/entscheidungs_oberflaeche/bogen_kontor_test.gd` (16 Tests grün); EO-Gesamtlauf 327 grün.
- **Offen:** Screenshots `wa-bogen.png`, `wa-dispo-bogen.png`, `wa-dispo-kontor.png`, `wa-kaufziele.png` (Web-Build + Playwright, Story 023) samt Pixelprüfung Zinnober (AC-51); Einhängen in `oberflaeche.gd` (Bogen in `_folge_oeffnen`, Kontor an `kontor_getippt`, Einträge an `ebene_aufsetzen`, Quelle für Wirtschafts-Lesesicht, `kasse_neu_ab`, Hausfarbe); Kaufsperre bei Dispo im Investieren-Blatt; Rahmen und Icon des Dispo-Bands.
- Eigene Entscheidungen: Posten aus der höchsten Periode im Hauptbuch; Balken = Erlöse − Betrieb − Zinsen; Uhrzeit `naechster_stichtag_s mod tag_s`; Unterzeile „Käufe warten, bis die Kasse wieder reicht.“ (vorläufig); Wirtschafts-Wortlaute in der EO-Wertedatei; Hausfarbe als `ColorRect`, Fallback Petrol.
