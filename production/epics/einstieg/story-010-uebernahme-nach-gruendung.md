# Story 010: Übernahme nach der Gründung

> **Epic**: Einstieg
> **Status**: Complete
> **Layer**: Presentation
> **Type**: Integration
> **Estimate**: M (etwa 1 Tag)
> **Manifest Version**: 2026-12-16
> **Last Updated**: 2026-12-19 (Umsetzung durch Bahn K, In Review)

## Context

**GDD**: `design/gdd/einstieg.md` (Regel 4; AC-4)
**Requirement**: `TR-einstieg-002` (Übergang aus dem Zustand Gründung), `TR-einstieg-005` (Schreibfehler nach der Gründung mit demselben Sheet)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Bestätigt der Spielstand beide Plätze der neuen Welt und geht der Kern nach Live, übernimmt der Einstieg nach dem Abgleiten des Blatts. Ist `teil1_fertig` false, beginnt Teil 1, sonst Ruhe bei 17. Scheitert das Schreiben, bleibt der Einstieg beim Ladebildschirm mit dem Sheet „Speichern nicht möglich“ und danach dem Hinweisband; kein Bedienelement öffnet das Blatt bis zum Neuladen.

**ADR Governing Implementation**: ADR-0002 §16 (neue Welt, `welt_angelegt` mit `ok`, `gescheitert`, `woanders_geoeffnet`, `nicht_verfuegbar`); ADR-0003 §2 (Gründung über `gruendung_bestaetigen`, Seed im Host); ADR-0007 Implementation Guidelines (Gründung nur aus der Bestätigung)
**ADR Decision Summary**: Die Bestätigung ruft `Host.gruendung_bestaetigen`; der Host erzeugt den Seed und ruft im nächsten `_process` `Kern.welt_gruenden`. Der Kern bleibt bis `welt_angelegt` in Laden. Bei `gescheitert` zeigt der Einstieg „Speichern nicht möglich“, und Identität geht in „Schreiben gescheitert“.
**ADR Version**: 2026-12-16 (ADR-0002, Last Verified); 2026-12-14 (ADR-0003); 2026-12-11 (ADR-0007)

**Engine**: Godot 4.7.2 | **Risk**: MEDIUM
**Engine Notes**: Headless mit `FAKE_SPIELSTAND` (verzögerte Bestätigungen) und Fake-Uhr.

---

## Acceptance Criteria

- [x] **AC-1 Erst nach beiden Plätzen (GDD AC-4).** Bestätigt der Fake-Spielstand die beiden Plätze einer neuen Welt mit 1 s Verzug und ist `teil1_fertig` false, meldet der Einstieg vor der zweiten Bestätigung keinen Beginn von Teil 1 und danach genau einen (Signal an die spätere Führung; Teil 1 selbst ist nicht Teil dieser Story).
- [x] **AC-2 Ohne Teil 1.** Mit `teil1_fertig` true meldet der Einstieg nach der zweiten Bestätigung „Ruhe“ statt Teil 1.
- [x] **AC-3 Schreibfehler.** Liefert `welt_angelegt` `gescheitert`, steht der Ladebildschirm mit dem Sheet „Speichern nicht möglich“, danach das Hinweisband, und kein Bedienelement öffnet das Gründungsblatt bis zum Neuladen.

---

## Implementation Notes

- Abbrechen im Gründungsblatt ruft `gruendung_bestaetigen` nie auf (Manifest Presentation, Forbidden).
- `woanders_geoeffnet` führt in die Sperre des Spielstands, nicht in diese Story.

---

## Out of Scope

- Gründungsblatt und „Spielstand importieren“ (Reederei-Identität; GDD AC-14 braucht ADR-0010)
- Teil 1 (spätere Stories nach den Epics Karte und Entscheidungs-Oberfläche)

---

## Files

- `src/anzeige/einstieg/einstieg.gd` (Zustand Gründung, Übergang, Signale `teil1_beginnt` und `ruhe_erreicht`, `welt_angelegt`, `gruendung_blatt_abgeglitten`)
- `src/anzeige/einstieg/verteilung.gd` (Bildschirm `LADEBILDSCHIRM`)
- `src/host/host.gd` (klein: `Eingaben.ist_app_quelle`; Einstieg erhält Quelle, Fortschritt und `welt_angelegt` der Gründung)
- `tests/integration/einstieg/einstieg_gruendung_uebernahme_test.gd` (neu)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/einstieg/einstieg_gruendung_uebernahme_test.gd` — must exist and pass

**Status**: [x] Created; 6 Tests grün (2026-12-19)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Dependencies

- Depends on: `production/epics/einstieg/story-002-eigenabschnitt-und-ladebeginn.md`, `production/epics/einstieg/story-005-speichern-nicht-moeglich-ohne-speicher.md`
- Wartet auf (ohne Story, nicht blockierend): Gründungsblatt aus Reederei-Identität; bis dahin Platzhalter
- Unlocks: Teil 1 (spätere Story)

---

## Completion Notes

**Umgesetzt (2026-12-19, Bahn K; Review durch den Koordinator steht aus)**

- Tests über den Produktweg des Hosts (`tests/integration/einstieg/einstieg_gruendung_uebernahme_test.gd`): Fake-Adapter in der App mit 1 s Verzug je Transaktion (`vorruecken`), Fake-Uhr des Hosts.
  - AC-1: `test_ac1_teil1_beginnt_erst_nach_der_zweiten_bestaetigung_und_genau_einmal` (mehr als ein Schritt, Zähler vor dem letzten Schritt 0, danach genau 1, später weiter 1).
  - AC-2: `test_ac2_mit_teil1_fertig_meldet_der_einstieg_ruhe`.
  - AC-3: `test_ac3_schreibfehler_zeigt_sheet_dann_ladebildschirm_mit_band_und_sperrt_das_blatt` (Sheet, nach dem Schließen Ladebildschirm mit Hinweisband, Blatt gesperrt, Kern nicht Live, keine Teil-1- oder Ruhe-Meldung).
  - Zusätzlich: `test_live_vor_dem_abgleiten_des_blatts_uebernimmt_erst_danach` und `test_live_bei_offenem_sheet_gilt_nach_dem_schliessen`.
- Der Einstieg übernimmt (L2-Pfad) erst, wenn Welt bestätigt (`welt_angelegt` `ok`), der Kern Live ist und das Blatt abgeglitten ist (`gruendung_blatt_abgeglitten()`, später vom Gründungsblatt gerufen). Die Reihenfolge der drei Meldungen ist beliebig; die Übernahme kommt mit der letzten. Teil 1 oder Ruhe nach `Einstieg.fortschritt.teil1_fertig()`.
- Reihenfolge-Regel aus einstieg/005 (Live bei offenem Sheet): gelöst. `kern_ist_live()` merkt Live vor; `sheet_schliessen()` wendet es an.
- Host-Änderungen (klein, `src/host/host.gd`; `host_gruendung.gd`, `src/kern` und `src/spielstand` unverändert): Im Ladebildschirm-Anhang baut der Host eine `SpeicherUmgebung` über dem Adapter des Starts (eigener `AuftragsZaehler` ab `UMGEBUNG_ERSTE_AUFTRAG_ID` = 1 000 000, weil die Ladepipeline mit eigenem Zähler ab 1 zählt und der Adapter nur über die ID zuordnet) und ruft `pruefen()`. Der Einstieg erhält daraus `ist_app_quelle` und `anzeigeart_bekannt_quelle`, dazu `fortschritt` (Eigenabschnitt) und die Verbindung `HostGruendung.welt_angelegt` mit `Einstieg.welt_angelegt`. `Host._process` ruft `anzeigeart_gemeldet()`. Ist die Anzeigeart beim Ladeergebnis noch nicht beantwortet, wartet der Einstieg mit der Verteilung (kein stiller Tab).
- Leer im Tab (Review-Befund 3, GDD Regel 2: L2 leer in der App, L3 leer im Tab): Der Spielstand meldet "leer" als L2. Der Einstieg bildet L2 im Tab auf L3 ab (Anleitung) statt auf einen Programmfehler (`Einstieg.auf_ladeergebnis`; `Verteilung` bleibt unverändert). L3 in der App bleibt ein Programmfehler. `anleitung_verlassen()` ("Im Browser probieren") führt in den Zustand Gründung. Das Gründungsblatt nach der Anleitung baut die Oberfläche später.
- Tests dazu: Unit `tests/unit/einstieg/einstieg_uebernahme_test.gd` (9 Tests: Abbildung L2 auf L3, Anleitung verlassen, Welt vor Blatt, ohne Bestätigung keine Übernahme, `nicht_verfuegbar` wie `ok`, zweites `welt_angelegt` ändert nichts, Warten auf die Anzeigeart); Integration: App ohne Quelle im Test (`_adapter.ist_app`) zeigt das Gründungsblatt, Tab zeigt die Anleitung.
- `welt_angelegt` mit `nicht_verfuegbar` zählt wie `ok` (ADR-0002 §16: der Kern geht dann sofort nach Live); nach der Übernahme ändert kein weiteres `welt_angelegt` etwas.

**Offen / Widersprüche**

- Das Gründungsblatt selbst fehlt (Reederei-Identität); `gruendung_blatt_abgeglitten()` ruft bis dahin der Test.
- Teil 1 und Ruhe sind nur Signal und Zustand; die Führung kommt in späteren Stories.
- `woanders_geoeffnet` ändert den Einstieg nicht (Sperre des Spielstands).
- Die Ladepipeline (`LadePipeline`) zählt mit eigenem Zähler ab 1, der Spielstand mit `Spielstand.auftraege()` ab 1: Die Gründung und der Schreiber teilen den Zähler des Spielstands, die Pipeline nicht. Heute gibt es keine gleichzeitigen Aufträge mit gleicher ID außer der Anzeigeart (gelöst über die hohe Start-ID); eine gemeinsame ID-Vergabe ist eine Frage an Bahn S.

Abschluss (Koordinator, 2026-12-19): Unabhängiges Review CHANGES REQUESTED; behoben: der Host bindet Tab oder App über eine `SpeicherUmgebung` an den Einstieg an (vorher galt im Produkt immer Tab), der Einstieg wartet bis zur Antwort, leer im Tab wird L3 statt Programmfehler, Tests ohne eigene Quelle über den Produktweg, `nicht_verfuegbar` wie `ok`, kein Zustandswechsel nach der Übernahme. Der Befund aus 005 (Live bei offenem Sheet) ist gelöst. Nachlauf: tests/unit/einstieg, tests/integration/einstieg, tests/integration/host, tests/unit/host grün. Offen: Gründungsblatt (Reederei-Identität), Führung in Teil 1, gemeinsame Vergabe der Auftrags-IDs zwischen Ladepipeline und Umgebung (heute eigener Zähler ab 1 000 000 im Host). Status Complete.
