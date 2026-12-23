# Story 053: Platzsicherung in Live und Kürzen des Journals

> **Epic**: Spielstand
> **Status**: In Review
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S (einige Stunden)
> **Manifest Version**: 2026-12-19
> **Last Updated**: 2026-12-23

## Context

**GDD**: `design/gdd/spielstand.md` (Regeln 7, 9, 10 und 14, Formel `platz_faellig`, AC-07, AC-08)
**Requirement**: keine eigene TR-ID; Lücke zwischen `PlatzSchreiber.platz_faellig` und Kern

Die Regel `platz_faellig` war umgesetzt und getestet, aber niemand rief sie in Live auf. Bei sichtbarem Tab entstand deshalb nie ein Platz, nur beim Verstecken und beim Nachholen. Ein Absturz verlor keinen Kauf, denn das Journal hat ihn. Er verlor aber alles, was nur im Platz steht, seit dem letzten Verstecken: den Einstieg, das Logbuch, die Messung und die Prognose-Ablage. Außerdem kürzte der Spieler-Bau das Journal nie, weil der Weg „in einem Zug“ das Log-Ende nicht weitergab.

**ADR Governing Implementation**: ADR-0002: Spielstand und Speicher-Port (§10); ADR-0001 (Entscheidung 2)
**ADR Decision Summary**: Plätze entstehen am Ereignisrand. Das Journal hält nur, was in keinem der beiden bestätigten Plätze steht.

**Engine**: Godot 4.7.2 | **Risk**: MEDIUM

---

## Acceptance Criteria

- [x] **AC-1** In Live bei sichtbarem Tab entsteht je `platz_takt_s` ein Platz. Ab `journal_platz_max` ungesicherten Spielerkommandos entsteht er früher.
- [x] **AC-2** Ein Absturz nach dem Takt behält die Eigenabschnitte des letzten Platzes und jeden Kauf. Er kostet höchstens einen Takt.
- [x] **AC-3** Zwei Plätze in Live kürzen das Journal, auch ohne `c_max_us`. Ein Eingriff mit Zwischenstand bleibt im Log (Regel 14).
- [x] **AC-4** Scheitert ein Schreiben, folgt der nächste Versuch höchstens einmal je Uhrsekunde.
- [x] **AC-5** Springt die Uhr zurück, zählt der Takt ab der neuen Uhr.
- [x] **AC-6** Wird der Tab bei offenem Platz versteckt, holt der Kern das Sichern nach dem Zeigen nach.
- [x] **AC-7** Fehlt `platz_takt_s` oder `journal_platz_max`, meldet der echte Spielstart `spielstand_werte.json` als Startfehler.

---

## Implementation Notes

- Der Kern fragt am Ende von `bild()` über `platz_regel_setzen` die Regel des Spielstands. Die Schwellen bindet der Host.
- Gezählt wird mit der Wanduhr. Nach einem Uhrsprung zurück steht die Spielzeit, der Takt läuft weiter.
- Nach dem Laden kennt der Kern die Zeit des letzten bestätigten Platzes nicht und beginnt bei 0. Das kostet höchstens einen zusätzlichen Platz.

---

## Test Evidence

| AC | Test |
|---|---|
| AC-1, AC-2, AC-4 bis AC-6 | `tests/integration/host/host_platz_takt_test.gd` |
| AC-3 | `tests/integration/host/host_platz_takt_test.gd`, `tests/integration/host/host_eingriff_zwischenstand_test.gd` (`test_plaetze_in_live_behalten_den_eingriff_im_log`) |
| AC-7 | `tests/integration/host/host_platz_takt_test.gd` (`test_fehlender_wert_ist_ein_startfehler`, zwei Fälle) |

### Messung im Browser (2026-12-22)

Release-Web-Bau mit Messinstrumenten auf dem Stand 541cc950 plus diese Änderung, Chromium auf dem Entwicklungsrechner, 390 × 844. Welt mit einem Kauf und sechs Grundsatzwechseln, 48 Stunden Spielzeit. Zeit je Platz im Kern; der Bau der Abschnitte kommt zum Schreiben hinzu. Während der Messung lief zeitweise eine fremde Testsuite mit.

| Lage | Abschnitte bauen | Schreiben in einem Zug | Schreiben, erste Scheibe (`c_max_us` 2000) | Bild mit Platz, ein Zug | Median aller Bilder |
|---|---|---|---|---|---|
| neue Welt | 0,3 bis 0,8 ms | 2,9 bis 3,8 ms | – | 23 bis 25 ms | 20 ms |
| nach 48 h | 0,9 bis 1,8 ms | 8,2 bis 12,9 ms | 0,3 bis 0,9 ms | 22 bis 43 ms | 20 ms |
| neue Welt, CPU 4-fach gedrosselt | 3,8 bis 4,4 ms | 31 bis 34 ms | – | 85 bis 92 ms | 49 ms |
| nach 48 h, CPU 4-fach gedrosselt | 6,3 bis 14,3 ms | 47 bis 139 ms | 1,5 bis 3,6 ms | 112 bis 323 ms | 78 bis 87 ms |

In einem Zug liegt der Platz über dem Maßstab von 2 ms (`c_max_us`). Auf schwachen Geräten ist alle `platz_takt_s` (120 s) ein Ruckler zu erwarten. Die Abhilfe steht als TD-001 im Register.

---

## Files

- `src/kern/kern.gd`, `src/kern/laden.gd`, `src/kern/ports/speicher_port.gd`
- `src/spielstand/speicher_bruecke.gd`, `src/host/host.gd`
- `tests/integration/host/host_platz_takt_test.gd`, `tests/integration/host/host_eingriff_zwischenstand_test.gd`
- `tests/integration/host/host_journal_laden_test.gd` (schaltet den Takt ab: Sie prüft den Weg über das Journal ohne Platz dazwischen)
- `tests/integration/spielstand/spielstand_kern_kodieren_scheiben_test.gd` (Testport kennt `c_max_us` 0 als „in einem Zug“)
- `tests/unit/simulationskern/simulationskern_kodieren_scheiben_test.gd` (ohne `c_max_us` ein Zug, aber mit Log-Ende)

---

## Offen

- **TD-001:** Der Spieler-Bau schreibt den Platz weiter in einem Zug. Bloß auf Scheiben umzustellen reicht nicht: Ein überlastetes Gerät gibt dem Kodieren nur 500 µs je Bild (`budget_min_us` × `kodier_anteil`). Aus den gedrosselten Werten folgen geschätzt 10 bis 20 s je Platz, `platz_frist_ms` sind 5 s. Das Spiel meldete dann fälschlich „nicht gesichert“.
- Auf dem iPhone nicht gemessen.

- Nachprüfung 2026-12-23: `tests/unit` und `tests/integration` von spielstand, simulationskern und host liefen zusammen grün (2375 Fälle mit karte-Integration und zwei Einzelsuiten; 5 Prüfungen der Build-Kennung brauchen ein Git-Repository und liefen einzeln grün). Status „In Review“; iPhone nicht gemessen.
