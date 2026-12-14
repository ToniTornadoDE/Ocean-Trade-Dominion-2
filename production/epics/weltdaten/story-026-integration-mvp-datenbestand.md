# Story 026: Integration, MVP-Datenbestand in der realen Datendatei

> **Epic**: Weltdaten
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-14

## Context

**GDD**: `design/gdd/weltdaten.md`
**Requirement**: `TR-weltdaten-011`, `TR-weltdaten-003`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0004: Regeldaten, Weltdaten und Datenformat
**ADR Decision Summary**: Die realen Dateien unter `assets/data/regeldaten/` und `assets/data/darstellung/` entstehen durch das Bauwerkzeug und bestehen die Ladeprüfung. Der MVP-Umfang beträgt 6 Regionen, 12 Häfen, 66 Distanzen, 2 Klassen mit den Kennungen aus dem GDD.
**ADR Version**: 2026-11-23

**Engine**: Godot 4.7.2 | **Risk**: MEDIUM
**Engine Notes**: Liest die reale Datei im Integrationstest über `FileAccess`; der Lader selbst bekommt weiter Text.

**Control Manifest Rules (this layer)**:
- Required: `regeldaten.json` nur vom Bauwerkzeug geschrieben; Regeldaten-Version erhöht sich bei jeder Inhaltsänderung.
- Forbidden: Handschrift an `regeldaten.json` oder `abdruecke.json`.
- Guardrail: Alle Zahlen als Strings; Namen als Schlüssel (`hafen.hamburg` und so weiter).

---

## Acceptance Criteria

*Aus GDD `design/gdd/weltdaten.md` (AC-28, Abschnitt „Inhalt des MVP“):*

- [x] Die reale Datendatei besteht die Ladeprüfung und enthält 6 Regionen, 12 Häfen, 66 Distanzen und 2 Schiffsklassen mit den Kennungen aus „Inhalt des MVP“ (Hamburg 1, Rotterdam 2, New York 3, Savannah 4, Santos 5, Buenos Aires 6, Dakar 7, Durban 8, Singapur 9, Schanghai 10, Sydney 11, Perth 12; Küstenfrachter 1, Hochseefrachter 2).
- [x] Das Bauwerkzeug baut die Daten ohne Abbruch, `dreiecke_geprueft` nennt 660, und die Distanzen liegen im Band zwischen 65 und 855 sm. (Das GDD-Band lautet seit der Freigabe vom 2026-12-14 65 bis 855 sm statt „etwa 670“; siehe Entscheidung)
- [x] `kennungen.json` enthält alle 6 + 12 + 2 Kennungen.

---

## Implementation Notes

*Aus GDD „Inhalt des MVP“ und Wertebereiche:*

Entsperrt wird die Story, wenn Hafenlagen, Küstenlinien und Bögen (Darstellungsdaten) und die Geld-Werte der Klassen vorliegen. Der Probelauf vom 2026-11-08 nennt zwei Paare (Savannah–Schanghai, Rotterdam–Singapur), bei denen die Dreiecksregel und das Band zwei Bögen verlangen; ob das genügt, zeigt erst der Lauf des Bauwerkzeugs.

---

## Out of Scope

- Gestaltung der Karte (Karte und Netzdarstellung).
- Werte der Geld-Felder (Wirtschaft und Abrechnung).

---

## Files

- `assets/data/regeldaten/regeldaten.json` (vom Werkzeug erzeugt)
- `assets/data/regeldaten/abdruecke.json`
- `assets/data/regeldaten/kennungen.json`
- `assets/data/darstellung/weltkarte.json` (Kopie von `assets/data/regeldaten/quelle/weltkarte.json`, vom Werkzeug nicht erzeugt)
- `tests/integration/weltdaten/weltdaten_mvp_bestand_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/weltdaten/weltdaten_mvp_bestand_test.gd` OR playtest doc

**Status**: [x] `tests/integration/weltdaten/weltdaten_mvp_bestand_test.gd` (9 Tests, grün)
**Kartenbild**: `production/qa/evidence/weltdaten-mvp-karte-vorlaeufig.png` (Begleittext `weltdaten-mvp-karte-vorlaeufig.md`; unverändert, trägt noch den Aufdruck „VORLAEUFIG – FREIGABE OFFEN“, die Freigabe steht in der Entscheidung unten)

---

## Dependencies

- Depends on: `production/epics/weltdaten/story-022-bau-werkzeug-lauf.md`, `production/epics/weltdaten/story-027-vorlaeufiger-mvp-quelldatenbestand.md` (Quelldaten: Hafenlagen, Küsten, Bögen, Klassenwerte)
- Unlocks: None
- Vermerk 2026-12-14 (producer, Sprint-15-Planung, Entscheidung des Nutzers vom 2026-12-14): Status von Blocked auf Ready. Hafenlagen, Küsten und Bögen liefert `weltdaten/story-027` als vorläufigen Bestand; die Freigabe durch den Nutzer anhand des Kartenbilds bleibt offen und ist kein Abschlusskriterium dieser Story. Die Geld-Felder der Klassen stehen vorläufig in GDD Weltdaten, Abschnitt `Wertebereiche` (K 7 200 000 / 800 000, H 24 000 000 / 2 600 000, roh, `skala_geld` 100); damit ist auch der zweite Teil des Blockers erledigt. Offen bleibt nur die Kante auf Story 027.

## Entscheidung

**2026-12-14, Nutzer:** Die vorläufige Weltkarte ist freigegeben (Bild `production/qa/evidence/weltdaten-mvp-karte-vorlaeufig.png`). Das GDD-Band der Distanzen lautet 65 bis 855 sm (a2c423f4, `design/gdd/weltdaten.md`). Die längste Distanz von 855 sm (Hamburg–Schanghai) ist damit entschieden: Lagen, Häfen, Distanzen und Bögen bleiben unverändert. Der Abschnitt `ereignisse` mit `ereignisarten` bleibt erhalten; die Regeldaten haben Version 3.

## Completion Notes

Abschluss 2026-12-14 (Bahn V, S16-17): AC 2 geschlossen, Status Complete. Änderung nur am Test `weltdaten_mvp_bestand_test.gd`; Daten, Quellen und Bild unverändert.

- `test_distanzen_liegen_im_wertebereich_ab_65` ersetzt durch `test_distanzen_liegen_im_gdd_band_65_bis_855` (kürzeste 65, längste genau 855, alle höchstens 1000). Neu: `test_regeldaten_version_3_behaelt_abschnitt_ereignisse` (Version "3", `ereignisarten` nicht leer). Kopfkommentar des Tests auf den freigegebenen Stand gebracht.
- Lauf: Test einzeln 9 von 9 grün (Exit 0); Gesamtsuite `bash tools/ci/run-tests.sh` 2162 Tests, 0 Fehler, Exit 0.
- Code-Review (Kernphasen, Testdatei): APPROVED WITH SUGGESTIONS. Engine-Helfer nicht gestartet (kein Agent-Werkzeug im Lauf); Engine-Prüfung daher NOT ASSESSED, eigene Durchsicht ohne Befund.
- Offen, nicht blockierend (Befund): Das Bild trägt den Aufdruck „VORLAEUFIG – FREIGABE OFFEN“ und der Begleittext `weltdaten-mvp-karte-vorlaeufig.md` den Vermerk „Freigabe offen“; beide gehören zu weltdaten/027 und blieben auf Anweisung unverändert. Die Küsten fehlen weiter in `darstellung/` (Befund ADR-0004, siehe oben). Ein Werkzeugschritt für die Kopie von `weltkarte.json` fehlt.
- Alt (Stand vor dem Abschluss, überholt): AC 2 war offen wegen 855 sm; erledigt durch die Entscheidung oben.

Umgesetzt 2026-12-14 (Bahn R, S15-10). Damals blieb die Story In Progress, weil ein AC nur zum Teil erfüllt war.

- Bau: `bauen.gd` ohne Optionen über die Quellen aus weltdaten/027 gelaufen, Exit 0, `dreiecke_geprueft: 660`. Erzeugt `regeldaten.json`, `abdruecke.json`, `kennungen.json` (Version 1, Abschnitt `welt`, ohne `ereignisse`). Inhalt der Quellen nicht geändert.
- AC 1 und AC 3: erfüllt. Belege `test_reale_regeldaten_bestehen_die_ladepruefung`, `test_zaehlung_und_kennungen_entsprechen_dem_gdd`, `test_haefen_liegen_in_den_gdd_regionen`, `test_kennungen_json_enthaelt_alle_kennungen`.
- AC 2: Bau ohne Abbruch und 660 belegt durch `test_bestand_ist_die_ausgabe_des_werkzeugs`; Untergrenze 65 und Wertebereich 30 bis 1000 durch `test_distanzen_liegen_im_wertebereich_ab_65`. **Offen:** längste Distanz 855 sm (Hamburg–Schanghai), GDD und AC nennen „etwa 670“. Kein Test dafür, damit die Suite grün bleibt. Entscheidung nötig: GDD-Band oder Quelldaten anpassen (Quelldaten gehören nach Freigabe der Karte).
- Eigener Entscheid: `assets/data/darstellung/weltkarte.json` ist eine byte-genaue Kopie von `quelle/weltkarte.json`; das Werkzeug schreibt sie nicht. Test `test_weltkarte_ist_lesbar_und_gleicht_der_quelle` hält Kopie und Leser (`Darstellung`) zusammen. Ein Werkzeugschritt dafür fehlt (Befund).
- Befund ADR-0004: Küsten liegen in `quelle/kuesten.json`, nicht in `weltkarte.json`; `darstellung/` enthält daher keine Küstenlinien.
- Handschrift-Wächter: der Test baut aus den Quellen neu und vergleicht mit den drei Dateien auf der Platte. Der Lauf dauert etwa 25 s.
- Vorläufig: Freigabe der Karte durch den Nutzer steht aus.
- Run result: N/A — Integration-Story ohne Bildschirmbeobachtung (Karte: Bild aus weltdaten/027).
