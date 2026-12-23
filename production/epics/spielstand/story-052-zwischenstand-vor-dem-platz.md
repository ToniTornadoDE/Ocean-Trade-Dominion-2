# Story 052: Zwischenstand-Datensatz liegt im Speicher, bevor ein Platz ihn nennt

> **Epic**: Spielstand
> **Status**: In Review
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S (einige Stunden)
> **Manifest Version**: 2026-12-19
> **Last Updated**: 2026-12-23

## Context

**GDD**: `design/gdd/nachweis.md` (Regel 12, Grund „Zwischenstand fehlt“), `design/gdd/simulationskern.md` (Regel 17)
**Requirement**: `TR-nachweis-008` (Zwischenstände und Versuchszähler persistiert)

Nach zwei Tagen Abwesenheit zeigte die Rückkehr bei allen Einträgen „Der Ausgangsstand für den Vergleich fehlt.“ Der Spieler-Bau hat keinen Wert `c_max_us`; der Kern übergibt dann 0 und meint „in einem Zug“. `ZwischenstandSchreiber` und `PlatzKodierer` rechneten mit 0 dagegen eine Einheit je Bild. Nach 204 Bildern war der Datensatz in der Messung noch nicht fertig. Wer vorher den Tab versteckte, bekam einen Platz, der den Zwischenstand nennt, ohne dass sein Datensatz im Speicher lag.

**ADR Governing Implementation**: ADR-0015: Schnittstellen des Nachweises (Lücke 4 = 4a); ADR-0002: Spielstand und Speicher-Port (§10)
**ADR Decision Summary**: Der Zwischenstand liegt als eigener Datensatz im Speicher, damit der Nachweis ein Neuladen überlebt. Beim Verstecken entsteht der Platz in einem Zug.

**Engine**: Godot 4.7.2 | **Risk**: MEDIUM

---

## Acceptance Criteria

- [x] **AC-1** `zwischenstand_schreiben_in_scheiben` mit `c_max_us` ≤ 0 kodiert in einem Zug und gibt den Datensatz im selben Aufruf an den Adapter. Die Bytes gleichen denen aus dem Weg in Scheiben. Ein wartendes Schreiben desselben `t_z` wird verworfen und als `gescheitert` gemeldet.
- [x] **AC-2** `platz_schreiben` schließt wartende Zwischenstände vorher ab. Ihre Aufträge gehen vor dem Platz an den Adapter.
- [x] **AC-3** Eingriff, Verstecken, Schließen, 48 Stunden Abwesenheit: Der Eintrag ist danach fertig und hat keinen Grund „nicht ermittelt“. Das gilt auch, wenn dazwischen einmal neu geladen wurde.
- [x] **AC-4** Die Rest-Karte ohne Ergebnis nennt ihren Namen: „Zusammenspiel/Markt: {Grund}“ (Nachweis Regel 12). Vorher begann der Satz mit „:“.

---

## Test Evidence

| AC | Test |
|---|---|
| AC-1, AC-2 | `tests/integration/spielstand/spielstand_zwischenstand_datensatz_test.gd` |
| AC-3 | `tests/integration/host/host_eingriff_zwischenstand_test.gd` (`test_ergebnis_ueberlebt_schliessen_und_lange_abwesenheit`, zwei Fälle) |
| AC-4 | `tests/unit/entscheidungs_oberflaeche/ergebniskarte_daten_aus_fenster_test.gd` (`test_nicht_ermittelter_rest_nennt_seinen_namen`) |

---

## Files

- `src/spielstand/zwischenstand_schreiber.gd`, `src/spielstand/platz_kodierer.gd`, `src/spielstand/speicher_bruecke.gd`
- `src/systeme/nachweis/nachweis_satz.gd`, `src/anzeige/oberflaeche/ergebniskarte_daten_aus_fenster.gd`, `assets/data/darstellung/nachweis_texte.json`

---

## Offen

- Einträge, die vor dieser Änderung schon „nicht ermittelt“ waren, bleiben es.
- Der Spieler-Bau hat weiterhin keinen Wert `c_max_us`, weil `host_klasse_b.gd` ihn zusammen mit `messschwelle_us` entfernt. Platz und Zwischenstand kodieren dort deshalb in einem Zug statt in Scheiben (ADR-0002 §10, Kern AC-52). Wie lange das auf dem Gerät dauert, ist nicht gemessen.
- Wird `c_max_us` im Spieler-Bau wieder gesetzt, bleibt ein Fenster: Stürzt der Tab ohne Verstecken ab, während ein Datensatz noch in Scheiben entsteht, fehlt er.
- Im Browser und auf dem iPhone nicht geprüft.

- Nachprüfung 2026-12-23: `tests/unit` und `tests/integration` von spielstand, simulationskern und host liefen zusammen grün (2375 Fälle mit karte-Integration und zwei Einzelsuiten; 5 Prüfungen der Build-Kennung brauchen ein Git-Repository und liefen einzeln grün). Status „In Review“; iPhone nicht gemessen.
