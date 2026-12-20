# Story 030: Host bindet Fertig-Quelle und Prognose-Ablage des Nachweises

> **Epic**: Nachweis
> **Status**: Complete
> **Layer**: Feature
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-19
> **Last Updated**: 2026-12-20 (angelegt als Folgearbeit aus dem Session-Stand, Review lean)

## Context

**GDD**: `design/gdd/nachweis.md` (Regeln 7, 11 und 12; Formulas `basis` mit `bk_min`, `erklaerwert_rang` mit `n_c` und `betriebskosten_tag_c`; Regel 6 mit der Prognose-Ablage)
**Requirement**: `TR-nachweis-005` (Ergebnisse eines Fensters atomar sichtbar); `TR-nachweis-015` (beim Fertigstellen liest der Nachweis die Prognose-Ablage der Eingriffs-ID)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Der Nachweis rechnet ein freigegebenes Fenster nur dann selbst fertig, wenn eine Fertig-Quelle gebunden ist (Story 015). Die Prognose-Ablage liest er nur über eine Ablage-Quelle (Story 012). Der Host bindet bisher keine der beiden. Im echten Spiel wird deshalb nie ein Fenster fertig, und `sp` bleibt ohne Prognose. Diese Story bindet beide Quellen in `Host._nachweis_zieltabellen_binden`, nach dem Vorbild von `fenster_max_quelle_setzen`.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§7 Lesewege des Nachweises, §8 Matrix der Fachaufrufe); ADR-0006: Kontrollverläufe und Nachweis-Persistenz
**ADR Decision Summary**: Der Nachweis liest nur die Lesesichten von Wirtschaft, Fracht, Schiffe, Liniennetz und Investitionen sowie die Prognose-Ablage. Er hält keine Kopie. Der Host bindet die Quellen und reicht nur Zahlen durch, keine Klassen anderer Systeme.
**ADR Version**: 2026-12-11 (ADR-0005); 2026-12-07 (ADR-0006)

**Engine**: Godot 4.7.2 | **Risk**: LOW
**Engine Notes**: Nur GDScript-Callables mit `bind`, wie die übrigen Quellen des Nachweises im Host.

**Control Manifest Rules (Global)**:
- Forbidden: Fließkomma; Klassen eines anderen Systems im Code eines Systems (der Host ist kein System); Fehler außer über den FehlerPort.

---

## Acceptance Criteria

- [x] **AC-1 Fenster wird fertig (echter Host-Start).** GIVEN der echte Host-Start mit angemeldetem Nachweis und eine gegründete Welt mit einer Linie, WHEN ein Spieler-Eingriff ein Fenster öffnet und das Fenster am Fensterende freigegeben wird, THEN ist das Fenster fertig, und der Eintrag des Eingriffs ist fertig, ohne Grund und mit `basis` ≥ 1.
- [x] **AC-2 Fertig-Eingaben aus echten Daten.** Die Fertig-Quelle liefert `messpunkte_s` aus den Prognose-Einstellungen, `erloes_grund` aus den Regeldaten der Wirtschaft, je Klasse die eigenen Schiffe und `betriebskosten_tag` aus der Lesesicht der Wirtschaft (Hauptverlauf) und als `bk_min` das kleinste `betriebskosten_tag`. Ohne Lesesicht (vor der Gründung) sind die Listen leer, ohne Absturz.
- [x] **AC-3 Ablage-Quelle.** Die Ablage-Quelle liefert für eine Eingriffs-ID mit Eintrag in der Prognose-Ablage `delta` und `erl_basis` dieses Eintrags, sonst ein leeres Dictionary. Sie liest bei jedem Aufruf neu.

---

## Implementation Notes

- `src/host/host.gd`: In `_nachweis_zieltabellen_binden` `fertig_quelle_setzen` und `ablage_quelle_setzen` mit Host-Methoden binden (`Callable(self, …).bind(e)`).
- Fertig-Quelle: eine Lesesicht `wirtschaft` aus `e.kern.lesesicht_register()`. Sie trägt `flotte` (Besitzer 1, aus der Lesesicht Schiffe) und `betriebskosten_tag` mit demselben Klassenschlüssel. Klassen in sortierter Schlüsselreihenfolge.
- Ablage-Quelle: `Prognose.ablage().eintrag(id)` am Kern; Schlüssel `Nachweis.ABLAGE_DELTA` und `Nachweis.ABLAGE_ERL_BASIS`.

---

## Out of Scope

- Bindung von `Nachweis.fehler_setzen` und `Prognose.bk_min_setzen` durch den Host (eigene Folgearbeit).
- Stand der Flotte genau zur Sekunde des Fensterendes (siehe Completion Notes, Abweichung).

---

## Files

- `src/host/host.gd`
- `tests/integration/host/host_nachweis_fertig_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/host/host_nachweis_fertig_test.gd` — must exist and pass

**Status**: [x] Angelegt und grün (4 Fälle)

---

## Dependencies

- Depends on: `production/epics/nachweis/story-012-prognose-ablage-beim-fertigstellen.md`, `production/epics/nachweis/story-015-fertigstellen-rest-und-zusammen.md`
- Unlocks: None

---

## Completion Notes

**Dateien**: `src/host/host.gd` (`_nachweis_zieltabellen_binden` bindet `fertig_quelle_setzen` und `ablage_quelle_setzen`; neu `_nachweis_fertig_eingaben_lesen`, `_nachweis_ablage_lesen`), `tests/integration/host/host_nachweis_fertig_test.gd` (4 Fälle, grün).

**ACs**
- AC-1: `test_fenster_mit_eingriff_wird_am_fensterende_fertig`. Echter Start der Hauptszene; über den Haken `kern_fabrik` nur Fake-Uhr, Fake-Scheibe und Fake-Speicher am Kern. Gründung, Linie und Schiffe wie nachweis/025, Eingriff `schiffszahl_setzen`, Fenster bis zur Grenze `fenster_max_s` der Datei (172 800 s; ein kürzerer Wert scheitert an der Prüfung des Laders gegen die Prognose). Vor der Host-Änderung rot aus dem richtigen Grund: freigegeben, aber nicht fertig.
- AC-2: `test_fertig_eingaben_stammen_aus_regeldaten_und_lesesicht_der_wirtschaft` (Gegenprobe der Flotte über die Lesesicht Schiffe, Kosten über die Weltdaten), `test_fertig_eingaben_ohne_lesesicht_sind_leer`.
- AC-3: `test_ablage_quelle_liest_den_eintrag_der_prognose` (leer ohne Eintrag; zweiter Messpunkt wird beim nächsten Aufruf gelesen).

**Abweichung**: Die Fertig-Quelle liest die Flotte zum Zeitpunkt der Freigabe, das GDD verlangt den Stand am Fensterende. Beide fallen zusammen, wenn die Kontrollen vor dem Fensterende fertig sind; sonst kann ein Kauf zwischen Fensterende und Freigabe `n_c` und damit nur den Beitrag `c_wt` verschieben. Kein ADR-Nachtrag nötig; eine genaue Lösung bräuchte einen Wert, den der Nachweis am Fensterende festhält.

**Befunde (Folgearbeit)**: Der Host bindet weder `Nachweis.fehler_setzen` (Warnung „kein FehlerPort gebunden“ beim ersten Fertigstellen) noch `Prognose.bk_min_setzen`.
