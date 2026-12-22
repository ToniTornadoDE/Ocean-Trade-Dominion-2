# Story 007: Gesten: erster Finger, Tipp gegen Ziehen, kein Nachlauf

> **Epic**: Karte und Netzdarstellung
> **Status**: Done with Notes
> **Layer**: Presentation
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-20
> **Last Updated**: 2026-12-22

## Context

**GDD**: `design/gdd/karte-und-netzdarstellung.md` (Regeln 13 und 14; Edge Cases „Eingabe“; Game Feel; AC-11, AC-22, AC-39)
**Requirement**: `TR-karte-004`, Teil von `TR-karte-007` (höchstens ein Bild Versatz zum Finger)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Eingabe der Karte: nur der erste Finger zählt, seine Touch-ID wird beim Aufsetzen gemerkt. Tipp unter `tipp_weg` und `tipp_dauer`, Ziehen nur in der Nahsicht 1:1 ohne Schwung, gesperrte Ränder und Freihaltezone nehmen nichts an. Ein Tipp während eines Übergangs springt ans Ende.

**ADR Governing Implementation**: ADR-0007: Darstellung (§7 Eingabe, Godot 4.6 und 4.7)
**ADR Decision Summary**: Berührungen als `InputEventScreenTouch`/`InputEventScreenDrag`; die Karte merkt sich den `index` des ersten Fingers und ignoriert alle anderen; aus Touch nachgebildete Maus-Ereignisse (`DEVICE_ID_EMULATION`) verwirft sie.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: `InputEvent.DEVICE_ID_MOUSE` (32), `DEVICE_ID_KEYBOARD` (16) seit 4.7; ob Web-Touch `DEVICE_ID_EMULATION` (−1) trägt, ist zu prüfen (ADR-0007 Verification Required 4). iOS liefert Touch-IDs ≠ 0 (Spike `netz-web-spike-2026-11-08`).

**Control Manifest Rules (this layer)**:
- Required: nur der `index` des ersten Fingers; Maus-Ereignisse mit `event.device == InputEvent.DEVICE_ID_EMULATION` verwerfen; `emulate_mouse_from_touch` bleibt an.
- Forbidden: `event.device == 0` oder Touch-Index 0 annehmen.

---

## Acceptance Criteria

- [x] **AC-11** (Regel 14, Gesten) **GIVEN** eine Fake-Eingabe mit Touch-ID −160538692, **WHEN** Bewegungen von 11 und 12 dp sowie Dauern von 499 und 500 ms gesendet werden, **THEN** ist nur 11 dp bei 499 ms ein Tipp. In der Übersicht ändert Ziehen den Ausschnitt nicht, in der Nahsicht folgt er 1:1 ohne Nachlauf. Ein zweiter Finger ändert nichts.
- [x] **AC-22** **GIVEN** einen laufenden Wechsel auf Nahsicht (nach 100 von 250 ms), **WHEN** getippt wird, **THEN** steht sofort das Endbild der Nahsicht, und der Tipp wird darin bewertet.
- [x] **AC-39** (Game Feel) **GIVEN** Nahsicht und ein Ziehen von 100 dp, **WHEN** der Finger losgelassen wird, **THEN** ändert sich der Versatz im nächsten Bild nicht mehr (kein Schwung), und während des Ziehens weicht der Versatz höchstens ein Bild vom Finger ab.

---

## Implementation Notes

- Gesperrt: links und rechts `rand_seite` 20 dp, oben `rand_oben` 24 dp plus Safe Area (bei Hinweisband `rand_oben_band` 44; Zustand aus `Karte.hinweisband_steht`, Story 003), unten die Freihaltezone `leiste_h` plus Safe Area; ein Tipp genau auf der Grenze gehört dem Rand.
- Ziehen beginnt ab `tipp_weg`; Versatz = Startversatz + Fingerweg, danach Klemmung `nah_versatz` (Story 003). Kein Tween beim Loslassen.
- Pinch, Doppeltipp, Langdruck: ohne Wirkung (Browser-Sperre selbst: Web-Plattform-Epic, Beleg in Story 024).
- Zeitquelle für `tipp_dauer` injiziert (Tests ohne Wanduhr).
- Ausgang eines Tipps an Story 008 (Treffer); im Lauf an Story 014.

---

## Out of Scope

- Story 008: Bewertung des Tipps (Ziel)
- Story 024: Browser-Sperren am Gerät
- Story 023: ≥ 55 FPS beim Ziehen am Gerät

---

## Files

- `src/anzeige/karte/karte_eingabe.gd` (neu), `src/anzeige/karte/karte.gd`
- `src/anzeige/karte/karte_ausschnitt.gd` (neu; Übersicht/Nahsicht, Versatz, laufender Wechsel; Grundlage für Story 010)
- `assets/data/darstellung/karte.json`, `src/anzeige/karte/karte_werte.gd` (ergänzt um `tipp_weg`, `tipp_dauer`)
- `tests/unit/karte/karte_gesten_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/karte/karte_gesten_test.gd` — must exist and pass.

**Status**: [x] Created; grün (siehe Completion Notes)

---

## Dependencies

- Depends on: `production/epics/karte/story-003-massstab-versatz-ringe.md`
- Unlocks: `production/epics/karte/story-008-treffer.md`, `production/epics/karte/story-010-nahsicht-welt-und-bildmass.md`

---

## Completion Notes

**Completed**: 2026-12-22
**Verdict**: COMPLETE WITH NOTES. ACs 3/3 in `tests/unit/karte/karte_gesten_test.gd` (12 Tests). AC-11: `test_ac11_tipp_unter_12_dp_und_500_ms` (Touch-ID −160538692; nur 11 dp bei 499 ms ist ein Tipp), `test_ac11_zurueckgekehrter_finger_tippt_nicht`, `test_ac11_uebersicht_ziehen_aendert_nichts`, `test_ac11_nahsicht_folgt_1_zu_1`, `test_ac11_zweiter_finger_aendert_nichts`. AC-22: `test_ac22_tipp_im_wechsel_springt_ans_ende` (nach 100 von 250 ms: beim Tipp läuft kein Wechsel mehr, Nahsicht steht). AC-39: `test_ac39_kein_schwung_und_kein_verzug` (Versatz im selben Ereignis = Startversatz + Fingerweg, nach dem Loslassen unverändert). Dazu gesperrte Ränder samt Grenze (`test_grenze_gehoert_dem_rand`), Hinweisband an der echten Karte (`test_karte_sperrt_oben_nach_hinweisband`), Klemmung am Weltrand, Langdruck/Doppeltipp und verworfene nachgebildete Maus samt Abbruch.
**Tests**: Karte-Suiten (unit + integration) 78 Tests, Exit 0. Volllauf `tools/ci/run-tests.sh` (gilt für 004, 005 und 007): Abbruch mit Exit 105 durch Parse Error in einer fremden Suite, siehe Deviations.
**Test Evidence**: `tests/unit/karte/karte_gesten_test.gd`. Run-and-observe: N/A (Logic); die Nahsicht zeichnet erst Story 010, Gesten am Gerät belegen Story 023/024.
**Deviations**:
- ADVISORY: Nahsicht und Wechsel gibt es als Zustand (`KarteAusschnitt`), aber `nah()`/`welt()` bleiben Stubs bis Story 010, und das Bild nutzt den Versatz der Nahsicht noch nicht. Die Tests setzen den Zustand direkt.
- ADVISORY: Ein Tipp geht an `Karte._tipp(bildpunkt)` (leer); Bewertung und `treffer` baut Story 008, „Tipp im Lauf“ Story 014.
- ADVISORY: ADR-0007 Verification Required 4 (ob Web-Touch `DEVICE_ID_EMULATION` trägt) bleibt offen; die Karte verwirft jedes Maus-Ereignis, also auch nachgebildete.
- ADVISORY: `src/anzeige/karte/karte.tscn` setzt seit Story 001 `mouse_filter = 2` (IGNORE). Im echten Spiel erreicht so keine Berührung `Karte._gui_input`; die Tests rufen `verarbeiten`/`_gui_input` direkt. Das Routing gegen die Controls der EO (STOP/PASS auf der Karte oder Weitergabe durch den Host) entscheidet die Verdrahtung mit Story 008/010 bzw. die EO-Session; die Szene bleibt hier unverändert.
- Der Volllauf nach dieser Story brach mit Exit 105 ab: Parse Error in der fremden Suite `tests/integration/messung/messung_rueckwirkung_test.gd:97` (Variable `p` doppelt). Kein Bezug zur Karte; die Karte-Suiten sind grün.
- Die Ergänzung der Implementation Notes zu `Karte.hinweisband_steht` lag uncommittet von einer anderen Session vor und ist mit diesem Commit übernommen.
**Reviewed by**: lean (Gates übersprungen)

## Calls beyond the design
- Die Karte nimmt Berührungen über `_gui_input` an (Viewport liefert `InputEventScreenTouch`/`ScreenDrag` an das `Control` unter dem Finger); echte Maus nutzt die Karte gar nicht, nicht nur die nachgebildete · kept 2026-12-22
- Ein Aufsetzen im gesperrten Rand oder auf der Grenze verwirft die ganze Geste; der Finger wird dann nicht gemerkt, ein zweiter Finger kann danach erster werden · kept 2026-12-22
- Tipp-Weg ist der größte Abstand zum Aufsetzpunkt während der Geste; Tipp-Lage ist der Aufsetzpunkt · kept 2026-12-22
- Abgebrochene Berührung (`canceled`) gibt keinen Tipp · kept 2026-12-22
- Neue Eingänge an `Karte` (nur ergänzt): `eingabe()`, `ausschnitt()`, `zeit_quelle_setzen(quelle)`; `_gui_input`; `einrichten` legt Ausschnitt und Eingabe an · kept 2026-12-22

**Nachtrag 2026-12-22 (Verdrahtung):** In `Karte._elemente_lesen` eingehängt; Weltdaten über `KarteWeltdaten` (Host aus `Darstellung`), Lesesichten über `Snapshot.sicht` mit injizierter Quelle als Rückfall; `karte.tscn` auf `MOUSE_FILTER_STOP`. Beleg: `production/qa/evidence/karte-verdrahtung/`.

**Nachtrag 2026-12-22 (Tipp bei langen Bildern; Tipplauf b4c7a06f, Befund 1):** Nach 48 h Abwesenheit nahm die Karte fast
keinen Tipp an. Ursache: Der Browser liefert das Loslassen erst nach dem laufenden Bild aus. Bei 150 bis 300 ms je Bild kam ein
Tipp von 80 ms mit 463 bis 1493 ms an, und ab `tipp_dauer` 500 ms gilt er als Langdruck. Jetzt zählt jedes Bild höchstens
`tipp_bild_max_ms` 100 ms zur Haltezeit; ein Langdruck bleibt ohne Wirkung. Im Browser (Bau Spieler, release, mit
Diagnoseausgaben, dieselbe Welt mit Grundsatz und 48 h): vorher 1 von 12 Tipps gewertet, nachher 12 von 12 bei gleich langsamen
Bildern; „Neue Linie“ nimmt Häfen wieder an. Die Touch-Ereignisse kamen aus Chromium über CDP; am Gerät nicht gemessen.
Bilder: `production/qa/evidence/karte-007/tipp-48h-hafen.png`, `tipp-48h-hafenwahl.png`. Die lange Bildzeit selbst (Befund 2)
liegt nicht an der Platzwahl und ist hier nicht behoben. `tipp_bild_max_ms` steht noch nicht in den Tuning Knobs des GDD.
