# Story 019: Beleg Frachtpunkte: Stufen, Umriss, Besitz und Platzmangel

> **Epic**: Karte und Netzdarstellung
> **Status**: In Review
> **Layer**: Presentation
> **Type**: Visual/Feel
> **Estimate**: M
> **Manifest Version**: 2026-12-20
> **Last Updated**: 2026-12-24

## Context

**GDD**: `design/gdd/karte-und-netzdarstellung.md` (Regel 10, Ebene 10; Interactions „Fracht und Nachfrage“: `teu_je_punkt` ist Stellschraube der Karte); übertragen aus `design/gdd/fracht-und-nachfrage.md` AC-57 bis AC-60 (Fracht-Epic: „brauchen ein Presentation-Epic“)
**Requirement**: `TR-karte-001` (Lesesicht Fracht); TR-fracht-011 (Panel ≤ 100 ms nach dem Tipp) gehört der Entscheidungs-Oberfläche, nicht der Karte
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Karte zeichnet wartende Ladung je Hafen als Punkte plus Zahl (`teu_je_punkt` 120). Diese Story belegt Stufen, Umriss für Ladung ohne Weg, Zählung ohne Besitzfarbe und das Ausweichen bei Platzmangel.

**ADR Governing Implementation**: ADR-0007: Darstellung (§1); ADR-0005 (Lesesicht Fracht und Nachfrage)
**ADR Decision Summary**: Die Karte liest wartende TEU je Hafen mit und ohne Weg aus der Lesesicht im Snapshot und rechnet nur die Darstellung (Punkte), keine Spielregel.
**ADR Version**: 2026-12-11 (ADR-0007); 2026-12-11 (ADR-0005)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Compatibility-Renderer im Web.

**Control Manifest Rules (this layer)**:
- Required: Lesen nur über `LesesichtPort`.

---

## Acceptance Criteria

*Übertragen aus `design/gdd/fracht-und-nachfrage.md`, Wortlaut unverändert:*

- [x] **Fracht AC-57** (Visual) **GIVEN** per Fixture gesetzte wartende Mengen ohne Umriss (alle mit Weg), **WHEN** der Screenshot `fn-punkte-stufen.png` entsteht, **THEN** zeigen die Häfen Punkte und Zahl nach der Tabelle. Gefüllte Punkte sind Kreise von 5 dp in Knochen-Zwei mit 2 dp Abstand auf dem Bogen, mindestens 3 dp vom äußersten Ring; die Zahl steht hinter dem fünften Punkt.
- [x] **Fracht AC-58** (Visual) **GIVEN** per Fixture gesetzte Mengen mit und ohne Weg im eigenen Netz, **WHEN** der Screenshot `fn-umriss.png` entsteht, **THEN** gilt die Tabelle. Umriss-Punkte haben eine Kontur von 1,5 dp in Knochen-Zwei und innen Petrol; gefüllte Punkte stehen zuerst. Im Bild kommen weder Zinnober noch Messing noch Hausfarbe vor, und kein Punkt pulsiert oder glüht.
- [x] **Fracht AC-59** (Visual) **GIVEN** Welt-Ladung, eigene und fremde Ladung an einem Hafen (je 120 TEU), **WHEN** der Screenshot `fn-besitz-gezaehlt.png` entsteht, **THEN** zeigt der Hafen 3 Punkte; kein Punkt trägt eine Besitzfarbe.
- [x] **Fracht AC-60** (Visual) **GIVEN** einen Hafen mit 720 TEU, einer Engpass-Marke und Namen bei erzwungenem Platzmangel, **WHEN** der Screenshot `fn-platzmangel.png` entsteht, **THEN** zeigt der Hafen die Engpass-Marke, 1 Punkt und die Zahl 720; der Name weicht zuerst.

---

## Implementation Notes

- Tabelle der Stufen: `design/gdd/fracht-und-nachfrage.md` (Visual/Audio) per Abschnitt lesen.
- `teu_je_punkt` 120 in `assets/data/darstellung/karte.json` (Stellschraube der Karte, Registry).
- Platzmangel: Rückfall der Frachtpunkte „1 Punkt plus Zahl“ aus `platz_kosten` (Story 005).
- Sign-off `art-director` in der Evidence-Datei.

---

## Out of Scope

- Story 020: Linienfilter, Schwinden, Zeitraffer
- Entscheidungs-Oberfläche: Hafen- und Linien-Panel (Fracht AC-65 bis AC-68)

---

## Files

- `src/anzeige/karte/ebene_fracht.gd` (neu)
- `production/qa/evidence/fn-punkte-stufen.png`, `fn-umriss.png`, `fn-besitz-gezaehlt.png`, `fn-platzmangel.png` (neu)
- `production/qa/evidence/karte-019-evidence.md` (neu, mit Sign-off)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Visual/Feel
**Required evidence**: die Screenshots oben + Sign-off in `production/qa/evidence/karte-019-evidence.md`.

**Status**: [~] `production/qa/evidence/karte-019-evidence.md`; nur Bildabnahme offen

---

## Dependencies

- Depends on: `production/epics/karte/story-005-platzwahl-sektoren-und-dichte.md`
- Unlocks: `production/epics/karte/story-020-beleg-frachtpunkte-filter-und-schwinden.md`

---

## Completion Notes

**Nachtrag 2026-12-22 (AC-60 mit Marke)**: `fn-platzmangel.png` neu aufgenommen: Rotterdam mit 720 TEU, zwölf fremden
Linien und Engpass-Marke (Fake-Sicht `engpass`, Hafen auf der Engpassliste des Spielers). Konsole: Marke 1 (Sektor 0,
Rückfall `wenigste`, 30 dp), Frachtpunkte `eins` mit 1 Punkt und „720“, Name `gekuerzt` („Rot.“). AC-60 bleibt offen
(ACs 3/4): Punkt und Zahl stehen 116 dp vom Kern und etwa 25 px vom linken Nachbarhafen, im Bild gehören sie also eher zu
diesem; „zeigt der Hafen 1 Punkt und die Zahl 720“ ist damit nicht belegt (Lupe `karte-019/fn-platzmangel-lupe.png`).
Ursache geprüft (headless, derselbe Fall mit und ohne Engpass-Liste): beide Male `eins`, Sektor 5, `fracht_radius` 116 dp.
Die Marke ist also nicht die Ursache, sondern die Suche nach außen der Platzwahl (Story 026, Frachtbogen): Sie geht bis
`MARKE_SCHRITTE · marke_mass` und hat keine Obergrenze im Verhältnis zum Abstand der Nachbarhäfen. Vor dem Frachtbogen
stand der Punkt bei 30 dp. Folgearbeit an Story 026; Sign-off `art-director` offen.

**Nachtrag 2026-12-22 (Auftrag C, erneut geprüft)**: Die Punkte stehen jetzt auf dem Bogen, den die Platzwahl reserviert
(`EbeneFracht.bauen(..., bogen_r)` mit `Ergebnis.fracht_radius`); die Frachtpunkte wählen vor dem Namen, der Name weicht
also zuerst. Die Karte zeichnet die Engpass-Marke seit Story 025/026. `fn-platzmangel.png` mit Marke ist nicht neu
aufgenommen: AC-60 bleibt teilweise.

**Stand**: 2026-12-22
**Verdict**: BLOCKED (bleibt In Progress). ACs 3/4: AC-57, AC-58, AC-59 erfüllt; AC-60 teilweise (1 Punkt und Zahl 720 bei
Platzmangel belegt; Engpass-Marke zeichnet die Karte noch nicht, Stories 025/026; Name weicht nicht sichtbar).
- Ebene 10 gebaut: `src/anzeige/karte/ebene_fracht.gd` (`EbeneFracht`): `punkte`, `umriss`, `zahl`, `bauen`, `radius`.
  Die Karte liest die Lesesicht `fracht` (neu in `Karte.benoetigte_sichten()`, Konstante `Karte.SICHT_FRACHT`) und zeichnet
  am Platz der Platzwahl (`fracht_sektor`, `fracht_form`): gezählt `wartend_gesamt`, Umriss = Anteil ohne Weg im Netz des
  Spielers (`weg_besteht` je Ziel). Umriss-Punkte über `Zeichenliste.Element.umriss` auf `FORM_KREIS`.
- Linienfilter (Nachtrag Story 012): Häfen der Linie zeigen nur `linie_wartend(L, hin|rueck, h)`, `hin` auf dem inneren,
  `rueck` auf dem nächsten Bogen; übrige Häfen behalten ihre Punkte unter der Abdeckung.
- `karte.json`: `teu_je_punkt` 120, `fracht_d` 5, `fracht_abstand` 2, `fracht_ring_luft` 3, `fracht_kontur` 1,5.
- Tests: `tests/unit/karte/karte_frachtpunkte_test.gd` (9), `KarteFakes.FakeFracht`; Karte-Suiten 199 Tests, Exit 0.
- Belege: `fn-punkte-stufen.png`, `fn-umriss.png`, `fn-besitz-gezaehlt.png`, `fn-platzmangel.png` und Lupen in
  `production/qa/evidence/karte-019/`; Beschreibung in `karte-019-evidence.md`.
- Eigene Entscheidungen: Bogenradius `max(R_STAPEL + 3 + 2,5, platz_abstand)` = 30 dp (Platz der Platzwahl); Gruppe der fünf
  Plätze mittig auf der Winkelhalbierenden, im Uhrzeigersinn gefüllt; Zahl eine halbe Textbreite weiter auf der Tangente;
  Linienfilter `rueck` auf dem zweiten Bogen.
- Offen: Engpass-Marke (AC-60), Platzwahl rechnet Frachtpunkte als Rechteck statt Bogen (Zahl kann den Namen berühren),
  Sign-off `art-director`. Der Kern liefert die Sicht `fracht` erst, wenn der Host die neue Liste anmeldet (er nimmt
  `benoetigte_sichten()` beim Start, keine Host-Änderung nötig).

**Nachtrag 2026-12-23** (gilt vor dem älteren Verdict oben): AC-60 erfüllt nach Korrektur der Platzwahl (Punkt und Zahl bleiben im Gebiet des eigenen Hafens), Test ergänzt. Status „In Review“.

**Nachtrag 2026-12-24**: Frachtpunkte und Zahl liegen auf keiner Linie (7c66196e). Der Belegvergleich zeigte danach an Häfen mit
mehreren Linien einen Rückfall auf 1 Punkt; die fünf Punkte rücken jetzt zuerst bis 10 dp nach außen (59644698). Dieses Ausrücken
steht nicht ausdrücklich in Regel 10 des Karten-GDD. Bilder dieser Story unverändert, die der Stories 020 bis 022 neu. Status bleibt
„In Review“, offen ist die Bildabnahme.
