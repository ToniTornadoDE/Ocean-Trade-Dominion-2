# Story 008: Installationsanleitung im Tab

> **Epic**: Einstieg
> **Status**: Complete
> **Layer**: Presentation
> **Type**: UI
> **Estimate**: M (etwa 1 Tag)
> **Manifest Version**: 2026-12-16
> **Last Updated**: 2026-12-19 (Umsetzung durch Bahn K, Review-Fixes, In Review)

## Context

**GDD**: `design/gdd/einstieg.md` (Regel 3; Open Questions OQ-1, OQ-2; AC-3)
**Requirement**: `TR-einstieg-003`, `TR-einstieg-004`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Im Tab bei leerem Speicher (L3) steht das Sheet „Als App installieren“ mit dem Satz „Dein Spielstand ist nur in der App dauerhaft sicher.“ und drei Schritten für iOS Safari; auf anderen Systemen ein allgemeiner Text. Genau ein Knopf „Im Browser probieren“ öffnet das Gründungsblatt im Tab; einen Install-Knopf gibt es nicht.

**ADR Governing Implementation**: ADR-0009 §6 (iOS- und App-Erkennung); ADR-0010 Entscheidungen 1 und 2 (Manifest `display: standalone`); ADR-0012 §2 (Header für das Manifest); ADR-0007 §1
**ADR Decision Summary**: Noch nicht entschieden. Nach Annahme: Der Host erkennt Tab gegen App und iOS gegen andere und reicht beides an die Darstellung; der Einstieg ruft `JavaScriptBridge` nie selbst.
**ADR Version**: 2026-12-14 (ADR-0009, ADR-0010, ADR-0012; Accepted am 2026-12-19)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Web-Export, `display-mode: standalone` und `navigator.standalone` nur über den Host; Erkennung im Godot-Web-Export NOT SOURCEABLE (GDD OQ-1).

---

## Acceptance Criteria

- [x] **AC-1 Anleitung (GDD AC-3).** In Chromium ohne Emulation von `display-mode: standalone` und mit leerem Speicher steht die Anleitung mit drei Schritten und genau einem Knopf „Im Browser probieren“; ein Tipp darauf öffnet das Gründungsblatt (Platzhalter bis Reederei-Identität).
- [x] **AC-2 Allgemeiner Text.** Mit einem User-Agent ohne iOS steht der allgemeine Text (ADR-0009 §6).
- [x] **AC-3 Belege.** Retained Screenshots `einstieg-anleitung-ios.png` und `einstieg-anleitung-allgemein.png` in `production/qa/evidence/`; der Handtest im Safari-Tab auf dem iPhone ist als offener Prüfpunkt im Evidence-Dokument vermerkt.

---

## Implementation Notes

- Texte aus den Texttabellen (writer), keine fest verdrahteten Sätze.
- Der spätere Weg „In die App umziehen“ aus dem Menü Spielstand gehört nicht in diese Story.

---

## Out of Scope

- Android-Install-Aufforderung (GDD OQ-2)
- Umzug über Export und Import, Link „Spielstand importieren“ (GDD AC-14)

---

## Files

- `src/anzeige/einstieg/anleitung.tscn`, `src/anzeige/einstieg/anleitung.gd` (neu)
- `src/anzeige/einstieg/einstieg_texte.gd`, `assets/data/darstellung/einstieg_texte.json` (Anleitungstexte)
- `src/anzeige/einstieg/einstieg.gd` (`ist_ios_quelle`, `ist_ios()`)
- `src/anzeige/einstieg/anleitung_werte.gd`, `assets/data/darstellung/anleitung.json` (Farben, Radien, Größen)
- `src/host/host_ios.gd` (neu, iOS-Erkennung nach ADR-0009 §6), `src/host/host.gd` (klein: `Eingaben.ist_ios_quelle`, Anleitung anhängen)
- `tests/web/einstieg_anleitung_test.gd/.tscn` (neu), `tests/web/testgeruest_web.gd` (Route), `export_presets.cfg` (Testbau-Filter)
- Tests: `tests/unit/host/host_ios_test.gd`, `tests/unit/einstieg/anleitung_test.gd`, `tests/integration/einstieg/einstieg_anleitung_test.gd`, `tests/integration/einstieg/einstieg_anleitung_szene_test.gd`
- `production/qa/evidence/einstieg-008-evidence.md` (neu)

---

## Test Evidence

**Story Type**: UI
**Required evidence**:
- Retained screenshots `production/qa/evidence/einstieg-anleitung-ios.png`, `production/qa/evidence/einstieg-anleitung-allgemein.png`

**Status**: Tests grün; Browserlauf der Testszene bestanden (Koordinator, beide Texte, Tipp öffnet das Gründungsblatt); Screenshots und Lauf über den Produktweg siehe `production/qa/evidence/einstieg-008-evidence.md`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Dependencies

- Depends on: `production/epics/einstieg/story-004-verteilung-l1-bis-l10.md`
- ADR-0009, ADR-0010, ADR-0012 (Accepted am 2026-12-19)
- Unlocks: keine

---

## Completion Notes

**Umgesetzt (2026-12-19, Bahn K; Review und Browserlauf durch den Koordinator stehen aus)**

- AC-1 (Anleitung, drei Schritte, genau ein Knopf, Tipp öffnet das Gründungsblatt): Headless belegt über den Produktweg des Hosts (`einstieg_anleitung_test.gd`: Tab zeigt die Anleitung mit einem Knopf, Tipp führt zu Gründungsblatt und nimmt die Anleitung weg, App zeigt keine Anleitung) und `anleitung_test.gd` (drei Schritte, ein Knopf, kein Install-Knopf). Chromium-Teil: offen, Route in den Evidence-Notizen.
- AC-2 (allgemeiner Text ohne iOS): `test_tab_ohne_ios_zeigt_den_allgemeinen_text`, `test_ohne_ios_steht_der_allgemeine_text`. Chromium-Teil offen.
- AC-3 (Belege): Screenshots offen; Evidence-Dokument angelegt, Handtest iPhone vermerkt als "nicht gemessen, vom Nutzer am 2026-12-15 als erfolgreich angenommen".
- Texte stehen in `assets/data/darstellung/einstieg_texte.json` (Titel, Sicherheitssatz, je drei Schritte für iOS und allgemein, Haltbarkeit, Knopf), geprüft von `EinstiegTexte` (genau drei nicht leere Schritte je Variante, kein stiller Ersatz).
- iOS-Erkennung: Es gibt noch keinen `PlattformPort` (ADR-0009 §2 nicht gebaut). Deshalb eine kleine Quelle wie bei `ist_app`: `HostIos.erkennen()` (Ausdruck aus ADR-0009 §6, nur im Web-Build, sonst `false`) als `Eingaben.ist_ios_quelle`, am Einstieg `ist_ios_quelle`/`ist_ios()`. Der Einstieg und die Anleitung rufen nie die Browser-Brücke. Die spätere `WebPlattform` ersetzt die Quelle.
- Der Host hängt die Anleitung an, wenn der Einstieg sie wählt (L3 im Tab), und nimmt sie beim Wechsel des Bildschirms weg. Der Tipp ruft `Einstieg.anleitung_verlassen()`.
- Web-Testszene: `?szene=einstieg_anleitung&ua=ios|allgemein`; Konsolenzeilen mit Präfix `EINSTIEG_ANLEITUNG: `.

**Abweichungen und offene Punkte**

- Nachtrag 2026-12-23 (TD-005): Hinter dem Sheet steht jetzt der Ladebildschirm mit Schriftzug. Reicht das Sheet auf kleinen Telefonen bis zur Bildmitte, steht der Schriftzug mittig zwischen Safe Area und Sheet; die UX-Spec legt diesen Fall nicht fest. Bild: `production/qa/evidence/einstieg-anleitung-schriftzug-und-band.png` (320 × 568, 375 × 667, 390 × 844).
- Stand der Story, inzwischen teils behoben: Kein Hinweisband "Probe im Browser", keine Safe Area, kein Schriftzug hinter dem Sheet, Standard-Schrift, Teilen-Symbol nur als Text (Platzhalter bis zur Entscheidungs-Oberfläche).
- Schriftskalierung bis 200 % (ADR-0009 §11) ist nicht eingebaut; sie hängt am `PlattformPort`.
- Der Umzug aus dem Menü Spielstand ("In die App umziehen", Variante Menü) gehört nicht in diese Story.
- Der Aufbau des Sheets ist ohne Rendering gebaut (Layout über `PRESET_BOTTOM_WIDE` und Container); die Sicht prüft der Browserlauf.

**Review-Fixes (2026-12-19)**

- Fehlen Texte oder Werte der Anleitung, setzt der Host `FEHLER_ANLEITUNG` mit `fehler_grund` und bricht den Start ab (wie beim Ladebildschirm); Test `test_texte_ohne_pflichtfeld_beenden_den_start_mit_fehler`. `Eingaben.einstieg_texte_roh` und `Eingaben.anleitung_werte_roh` kommen aus den Dateien.
- `HostIos.erkennen` hat Unit-Tests (`host_ios_test.gd`: außerhalb des Web `false`, Ausdruck nennt die drei Wege der ADR).
- Produktweg im Testbau-Export: Route `?szene=einstieg_produkt` startet den echten Host mit `produktions_eingaben` (ohne `ua`). Der Host schreibt beim Erscheinen der Anleitung einmal `EINSTIEG: ANLEITUNG ios=ja|nein`.
- Advisory erledigt: `ua` exakt geparst über `testgeruest_web.gd` (`startsuche`, `parameter`), Timer ohne Closure, Farben, Radien und Größen aus `anleitung.json` (`AnleitungWerte`, ohne Fallback), `accessibility_name` an Sheet und Knopf (Property in 4.7.2 am installierten Editor geprüft; die Referenz in `docs/engine-reference` nennt sie nicht), Doc-Kommentare der Host-Konstanten, `strip_edges()` in `EinstiegTexte`, Unit-Test mit Fixture-Strings (Dateivergleich im Integrationstest), Accessoren an der Testszene, kürzerer Testname, Test "zweites `bildschirm_gewaehlt` hängt nur eine Anleitung an".

Abschluss (Koordinator, 2026-12-19): Unabhängiges Review CHANGES REQUESTED (leerer Tab bei fehlenden Texten, `HostIos.erkennen` ohne Test, AC-2 ohne echten User-Agent); behoben: `FEHLER_ANLEITUNG` bricht den Start ab, Tests für `HostIos`, Route `?szene=einstieg_produkt` über den echten Host. Chromium (Playwright) mit UA-Override: iPhone-Safari `EINSTIEG: ANLEITUNG ios=ja`, Desktop-Chrome `ios=nein`; Testszene mit Tipp `GRUENDUNGSBLATT offen`, `ENDE BESTANDEN`. Screenshots in production/qa/evidence/ (einstieg-anleitung-ios.png, -allgemein.png, -nach-tipp.png, -produkt-ios.png, -produkt-allgemein.png). iPhone-Handtest nicht gemessen, vom Nutzer am 2026-12-15 als erfolgreich angenommen. Volle Suite grün (3663 Fälle). Offen: Schriftskalierung bis 200 % und `PlattformPort` (ADR-0009 §2, §11), Gründungsblatt (Platzhalter). Status Complete.
