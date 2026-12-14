# Nachweis Ladefehler stoppt den Start (Story weltdaten/023, AC-22, AC-27)

Lauf: `tests/integration/weltdaten/weltdaten_ladefehler_start_test.gd`, 2026-12-14, Testlauf headless über
`Host.starten` (host/009) mit `FakeSpeicher` und den Fixtures `RegeldatenVarianten` und `AbdruckHelfer`.
4 Tests, alle grün.

| AC | Test | Beobachtung |
|---|---|---|
| AC-22 Start, Wortlaut | `test_verstoss_klasse_a_startet_nicht_meldet_wortlaut_und_laesst_plaetze_bytegleich` | `fehler = daten_beschaedigt`, kein Kern, kein Spielstand, `meldung` und `Host.startmeldung()` gleich dem Wortlaut |
| AC-22 Protokoll | derselbe | `Ergebnis.verstoss`: Art `verweis`, Feld `region_id`, Kennung `1` (Hafen 1 verweist auf Region 99) |
| AC-22 Plätze | derselbe | Plätze A und B vorher und nachher bytegleich, Zahl der Platz-Schreibaufrufe unverändert |
| AC-22 Export | derselbe | Rohexport `LWRO` trägt beide Plätze unverändert. `LWEX` mit gültigem Platz prüft `weltdaten_entfernte_kennung_test.gd` |
| AC-22 Gegenprobe | `test_gegenprobe_gueltige_regeldaten_starten` | Dieselben Plätze, gültige Regeldaten: Start gelingt |
| AC-27 fehlende Daten | `test_fehlende_darstellung_gleiche_pruefsumme_gerade_protokoll_und_start` | Prüfsumme des Kerns gleich, alle Paare in `darstellungsfehler`, leere Bogenlisten, ein Eintrag `darstellung_fehlt`, Start gelingt |
| AC-27 fehlerhafter Bogen | `test_fehlerhafter_bogen_gleiche_pruefsumme_leere_bogenliste_protokoll_und_start` | Prüfsumme gleich, Paar leer und in `darstellungsfehler`, Eintrag `darstellung_fehlerhaft` mit Kennung `a:b`, Start gelingt |

Grenzen:
- Kein Screenshot: Die Startfehler-Meldung ist kein Bildschirm; der UI-Anteil liegt als AC-B1 bei
  `production/epics/host/story-009-host-verdrahtung-kern.md` (Übertrag 2026-12-14, künftiges Epic Einstieg).
- Der Host schreibt kein Protokoll; "Protokoll" heißt hier der Verstoß als Daten (`Ergebnis.verstoss`, `Darstellung.protokoll()`).
- Laden-Pipeline und Platzschreiben des Spielstands laufen in dieser Story nicht: Bei Klasse A entsteht kein
  Spielstand, der Speicher wird nicht angefasst.
