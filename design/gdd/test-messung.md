# Test-Messung

> **Status**: Approved (Re-Review vom 2026-11-17, Rest-Blocker B1 danach behoben; vom Nutzer am 2026-11-17 freigegeben)
> **Author**: Nutzer + Claude (design-system)
> **Last Updated**: 2026-12-24 (Regel 3 und AC-27: Der Vorlauf der Gründung ist kein Besuch; Entscheidung des Nutzers 2026-12-24, neuer Einstieg); zuvor 2026-12-23 (Sheet „Messung teilen“ in der Form des Export-Sheets, Variante A; AC-25 Messung der Übernahme in Paketen, ADR-0008 §7; beides vom Nutzer freigegeben); zuvor 2026-12-22 (Nachtrag Regel 3: Besuchssatz der Gründung im ersten Platz der neuen Welt, ADR-0002 §15, vom Nutzer freigegeben); zuvor 2026-12-06 (Folge-Änderungen aus ADR-0001 bis ADR-0008, freigegeben vom Nutzer); zuvor 2026-11-23 (Cross-Review D5: eigene Nachweis-Grenze für Investitionen); zuvor 2026-11-22 (Warnungen aus dem Cross-Review: S3-b); zuvor 2026-11-22 (Zeitraffer, Rückkehr, Logbuch in den Dependencies; Satz Bidirektionalität)
> **Last Verified**: 2026-11-16
> **Creative Director Review (CD-GDD-ALIGN)**: NOT ASSESSED 2026-11-16 — Lean-Modus, Gate übersprungen
> **Implements Pillar**: Säule 3 (Jeder Eingriff zeigt sich) und Säule 4 (Kurzer Besuch, volle Wirkung) als Messgrundlage der Abbruchkriterien 2 und 4

## Summary

Die Test-Messung schreibt während des Echtzeit-Tests unsichtbar im Spielstand mit, an welchen Tagen eine Testperson das Spiel öffnet und ob die Prognose die Richtung der nachgewiesenen Wirkung getroffen hat. Die Testleitung bekommt die Rohdaten über „Messung teilen“ als kurzen Text und wertet sie mit einem kleinen Werkzeug je Runde aus. So sind die Abbruchkriterien 2 und 4 des Konzepts ohne Server messbar, und das Spiel zeigt dabei nie einen Zähler oder eine Quote.

> **Quick reference** — Layer: `Polish` · Priority: `MVP` · Key deps: `Simulationskern, Spielstand, Prognose, Nachweis`

## Overview

Die Test-Messung ist eine Messschicht auf der Host-Seite. Sie protokolliert während des Echtzeit-Tests zwei Dinge im Spielstand: an welchen Tagen eine Testperson das Spiel öffnet, und ob die Prognose die Richtung der später nachgewiesenen Wirkung getroffen hat. Je Besuchsbeginn schreibt sie die Wanduhr in UTC mit, den Zeitzonen-Offset des Geräts, die Build-Version sowie Stilmaß und erschlossene Regionen. Je Eingriff übernimmt sie Prognose-Stufe und Ergebnis-Stufe aus dem Nachweis, sobald dessen Fenster bereit ist, dazu Vergleichscode, Abstand und das Flag „vollständig“ der Prognose. Die Daten liegen im reservierten Abschnitt `messung` jedes Platzes (Spielstand Regel 6). Sie wirken nie auf die Simulation zurück und gehören nicht zu ihrer Prüfsumme.

Spieler sehen im Spiel weder Zähler noch Quote. Nur der Menüpunkt „Messung teilen“ gibt die Rohdaten als kurzen Text aus, und die Testleitung wertet sie außerhalb des Spiels aus. Ohne dieses System wären die Abbruchkriterien 2 (Prognose-Richtung) und 4 (Rückkehr an mindestens 10 von 14 Tagen) ohne Server nicht messbar. Die Entscheidung bei Prüfpunkt C fiele dann aus dem Bauch.

## Detailed Design

### Core Rules

**Grundsatz**

1. Die Test-Messung läuft nur auf der Host-Seite. Sie liest die Wanduhr und den Zeitzonen-Offset über den Host. Der Kern ruft nie eine Wanduhr auf (Simulationskern AC-02). Sie liest Kern, Nachweis, Prognose und Investitionen nur über deren Lesesichten. Sie schreibt in keinen Simulationszustand, in kein Log und kein Journal und vergibt keine Kommandos. Messen oder Nichtmessen ändert die Prüfsumme des Simulationszustands nie.
2. Die Messung läuft nur, wenn der Datenwert `messung_aktiv` true ist (Start true im MVP). Steht er auf false, schreibt sie nichts, und „Messung teilen“ ist verborgen. Ein vorhandener Abschnitt `messung` bleibt dabei unverändert im Platz. Alle Datenwerte der Test-Messung (`messung_aktiv`, `besuche_max`, `eingriffe_max`, `builds_max`, `weltwechsel_max`, `test_tage`) sind **Klasse B** (Simulationskern, Tuning Knobs): Sie stehen in der Klasse-B-Datei außerhalb der Regeldaten-Version. Ein Umschalten ändert deshalb weder die Regeldaten-Version noch Zwischenstände; offene Nachweise bleiben gültig, und Regel 1 hält.

**Besuche**

3. Ein Besuch beginnt bei einem dieser drei Auslöser; die Test-Messung legt keinen eigenen fest:
   - der Kern meldet ein Öffnen (Simulationskern Regel 17 mit `besuch_pause_s`, AC-40 und AC-62);
   - Spielstand geht nach einer bestätigten neuen Welt nach Bereit und der Kern nach Live (Spielstand, States and Transitions und Edge Case „neue Welt angelegt“). Das deckt den ersten Start und den Weltwechsel ab;
     *Nachtrag 2026-12-22 (vom Nutzer freigegeben am 2026-12-22):* Der Besuchssatz dieses Auslösers steht schon im ersten Platz der neuen Welt, mit der Wanduhr und den übrigen Werten der Gründung (ADR-0002 §15). So geht er nicht verloren, wenn der Tab vor dem nächsten Sicherungspunkt schließt. Beim Übergang nach Live kommt kein zweiter Satz dazu, auch wenn der Kern dabei ein Öffnen meldet oder vorher den Vorlauf der Gründung rechnet. `wand_utc_s` ist der Zeitpunkt der Bestätigung, nicht die frühere Gründungssekunde der Welt (Entscheidung des Nutzers 2026-12-24, neuer Einstieg);
   - ein Import ist geladen (Spielstand Regel 16), und der Kern hat beim selben Laden kein Öffnen gemeldet.

   Je Laden oder Weltstart entsteht höchstens ein Besuchssatz. Je Besuchsbeginn hängt sie einen **Besuchssatz** an:
   - `wand_utc_s`: Wanduhr in Sekunden seit der UTC-Epoche;
   - `offset_min`: Zeitzonen-Offset des Geräts in diesem Moment, in Minuten;
   - `build`: Index in die Build-Liste (Regel 9);
   - `hub_pm`: Stilmaß des Spielers zu diesem Zeitpunkt (Investitionen und Netzstile, Formel; die Zahl, nicht das Etikett);
   - `regionen`: Zahl der erschlossenen Regionen des Spielers.

   `hub_pm` und `regionen` werden beim Besuchsbeginn gelesen, also vor dem Nachholen; sie zeigen den Stand beim Verlassen des letzten Besuchs. Beim Weltstart gilt der Startzustand.

   Der Satz wird beim Öffnen angehängt, also vor dem Sicherungspunkt am Ende des Nachholens (Spielstand Regel 7). So steht auch ein kurzer Besuch im nächsten Platz, ohne auf `platz_takt_s` oder das unzuverlässige Sichern beim Verstecken zu warten.
4. Beim ersten Besuchssatz einer Messung setzt sie zusätzlich `start_utc_s` und `start_offset_min`. Der lokale Kalendertag dieses Satzes ist Testtag 1 (Formel `lokaler_tag und testtag`). Dabei entsteht auch die Kennung `person`: 8 zufällige Hex-Zeichen, ein Pseudonym ohne Personendaten. Sie bleibt bei einem Weltwechsel und reist beim Import mit; die Auswertung ordnet damit mehrere Texte derselben Testperson zu.

**Eingriffe**

5. Erreicht ein Nachweis-Fenster den Zustand Bereit (Nachweis, States and Transitions), übernimmt die Test-Messung für jeden Eingriff dieses Fensters einen **Eingriffssatz**:
   - `eingriffs_id` und `art` (Kommando-Art) aus der Lesesicht des Nachweises. `art` ist der Index in die feste Liste `arten`: 0 `takt_setzen`, 1 `schiffszahl_setzen`, 2 `grundsatz_setzen`, 3 `linie_kaufen`, 4 `kai_kaufen`, 5 `linie_aufloesen`. Das sind genau die Kommandos mit Eingriffs-ID (Nachweis Regel 1). Kommandos mit ID 0 (`schiff_kaufen`, `region_erschliessen`, alle KI-Kommandos) erzeugen nie einen Satz. Eine neue Eingriffs-Art braucht eine neue `LWME`-Version;
   - `status`: 0 = bewertet, 1 = ohne Prognose (`vergleich` = 9), 2 = nicht ermittelt (Nachweis Regel 12), 3 = bewertet, aber mit Kauf im Fenster (Regel 7);
   - bei Status 0: `sp`, `se`, `vergleich` und `abstand` genau so, wie der Nachweis sie rechnet (Formel `vergleich`). Die Test-Messung rechnet keine eigene Prognose-Stufe;
   - `vollstaendig`: das Flag „vollständig“ des Ablage-Eintrags der Prognose zu dieser Eingriffs-ID (Prognose Regel 13). Fehlt der Eintrag, steht 0;
   - `build`: Index des Builds zum Zeitpunkt der Übernahme.

   Kommandos der KI-Reederei tragen die ID 0. Sie sind keine Eingriffe und erscheinen nie.
6. Jede Eingriffs-ID wird je Welt höchstens einmal übernommen. Der Kern vergibt die IDs aufsteigend aus einem Zähler (Simulationskern Regel 15). Die Messung hält deshalb im Kopf `letzte_id` (4 Byte): die höchste ID, die sie behandelt hat, übernommen oder verworfen. Eine ID ≤ `letzte_id` wird übersprungen. Erreicht dasselbe Fenster nach einem Neuladen erneut Bereit, kommen keine doppelten Sätze dazu, und `eingriffe_verworfen` steigt nicht erneut. Ein Weltwechsel setzt `letzte_id` auf 0 (Edge Cases).
7. Investitionen ohne Prognose (`linie_kaufen`, `kai_kaufen`, `linie_aufloesen`) bekommen Status 1. Maßnahmen über `eingriffe_nachweis_max` und Investitionen über `investitionen_nachweis_max` hinaus bekommen Status 2 (Simulationskern Regel 18; Cross-Review D5); bei einer Investition gilt das, weil „nicht ermittelt“ vor „ohne Prognose“ geht. Beide zählen nicht für die Trefferquote, stehen aber in der Liste. Hat der Spieler im selben Nachweis-Fenster nach `t_i` dieses Eingriffs einen Kauf angenommen (`schiff_kaufen`, `linie_kaufen`, `kai_kaufen`, `region_erschliessen`, `linie_aufloesen`; gelesen über `LesesichtPort.log_lesen(ab_index, max_n)`, die Kopien der Log-Einträge mit Spielzeit liefert (ADR-0007, Abschnitt 4)), bekommt ein sonst bewerteter Eingriff Status 3: `sp`, `se`, `vergleich` und `abstand` stehen wie bei Status 0, er zählt aber nicht für die Trefferquote und wird getrennt ausgewertet, weil der Kontrollverlauf den Kauf enthält, die Prognose nicht (Entscheidung des Nutzers, 2026-11-22, Cross-Review S3-b).

**Halten**

8. Alle Sätze liegen im Abschnitt `messung`, Version 1, jedes Platzes (Spielstand Regel 6). Sie werden mit jedem Platz gesichert, sind Teil der Datenprüfsumme des Platzes, aber nicht der Prüfsumme des Simulationszustands.
9. Die **Build-Liste** hält jede Build-Kennung einmal: den Versionstext, den der Build beim Export setzt. Ein Satz speichert nur den Index. Eine Kennung hat höchstens 32 Byte UTF-8; eine längere wird beim Speichern auf die letzte vollständige Zeichengrenze davor gekürzt. Höchstens `builds_max` Einträge. Der letzte Platz ist für „überzählig“ reserviert, echte Kennungen belegen höchstens `builds_max` − 1 Plätze. Jeder weitere Build bekommt den Index von „überzählig“ und erhöht `builds_verworfen`; so mischt er sich nie mit einer echten Runde.
10. Besuchs- und Eingriffsliste fassen höchstens `besuche_max` und `eingriffe_max` Sätze. Ist eine Liste voll, bleiben die vorhandenen Sätze. Neue Sätze werden nicht angehängt, nur `besuche_verworfen` oder `eingriffe_verworfen` steigt. So bleibt der Testbeginn immer erhalten. Beim Start fassen die Listen zwei Runden zu je 14 Tagen auch im schlimmsten Fall (2 · 56 Besuche, 2 · 168 Eingriffe; Formel `messung_groesse`). Für jede weitere Runde gilt das Testprotokoll (Open Questions 4).

**Anzeige und Ausgabe**

11. Das Spiel zeigt aus der Messung nichts an: keinen Tageszähler, keine Quote, keinen Prozentwert und keinen Hinweis auf Serien (Säule 4; Prognose Regel 9).
12. **Messung teilen** steht im Menü Spielstand, sofern `messung_aktiv` true ist. Es baut aus `messung` einen Text im Format `LWME` Version 1 (JSON, Felder in UI Requirements). Er enthält nur Messdaten, keinen Simulationszustand und kein Log. Aktionen: „Als Text kopieren“ und „Datei teilen“ (`otd-messung-JJJJ-MM-TT.json`). Der Text enthält nur Rohwerte, keine Quote.
13. Im Spielstand-Export (`LWEX`) reist `messung` automatisch mit, weil der Abschnitt Teil des Platzes ist.

### States and Transitions

| Zustand | Bedeutung | Übergang |
| ---- | ---- | ---- |
| Aus | `messung_aktiv` = false, nichts wird geschrieben, Menüpunkt verborgen | → Läuft, wenn ein Build mit `messung_aktiv` = true lädt |
| Läuft | Sätze werden angehängt | → Voll (je Liste), wenn `besuche_max` bzw. `eingriffe_max` erreicht ist |
| Voll | Die Liste bleibt, nur der Zähler „verworfen“ steigt | bleibt dauerhaft; ein Weltwechsel ändert daran nichts (Edge Cases). Nur eine neue Messung in einem leeren Speicher beginnt wieder mit Läuft |

„Voll“ gilt für jede Liste einzeln. Eine volle Besuchsliste hält die Eingriffsliste nicht an.

### Interactions with Other Systems

| System | Richtung | Daten | Besitzer der Schnittstelle |
| ---- | ---- | ---- | ---- |
| Simulationskern | liest | Signal „Öffnen“ (Besuchsbeginn) | Kern |
| Host (Plattform) | liest | Wanduhr UTC, Zeitzonen-Offset, Build-Kennung | Host |
| Nachweis | liest | Lesesicht je Fenster bei Bereit: Eingriffs-ID, Art, `sp`, `se`, `vergleich`, `abstand`, „nicht ermittelt“ | Nachweis |
| Prognose | liest | Ablage je Eingriffs-ID: Flag „vollständig“ | Prognose |
| Investitionen und Netzstile | liest (weich) | `hub_pm`, Zahl erschlossener Regionen des Spielers | Investitionen |
| Spielstand | liefert/liest | Abschnitt `messung` zum Sichern und beim Laden; Menü Spielstand trägt „Messung teilen“ | Spielstand (Abschnitt, Menü), Test-Messung (Inhalt) |

`systems-designer`, `gameplay-programmer` und `engine-programmer` nicht konsultiert (Lean-Modus); vor der Produktion manuell prüfen.

## Formulas

Die Test-Messung rechnet im Spiel nur Tag und Größe. `rueckkehr_tage` und `trefferquote_pm` sind Auswertungsformeln: Die Testleitung rechnet sie außerhalb des Spiels aus dem `LWME`-Text (Regel 11). Sie stehen hier, damit jede Auswertung dieselbe Definition nutzt.

### lokaler_tag und testtag

The lokaler_tag formula is defined as:

`tag_lokal = ⌊(wand_utc_s + offset_min · 60) / 86 400⌋`; `testtag = tag_lokal − tag_lokal(start_utc_s, start_offset_min) + 1`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| wand_utc_s | int | 0 bis 2^62 | calculated | Wanduhr des Besuchssatzes, Sekunden seit der UTC-Epoche (Host) |
| offset_min | int | −720 bis +840 | calculated | Zeitzonen-Offset des Geräts beim Besuch, Minuten |
| start_utc_s, start_offset_min | int | wie oben | calculated | Werte des ersten Besuchssatzes (Regel 4) |
| tag_lokal | int | ≥ 0 | calculated | Lokaler Kalendertag seit der Epoche |
| testtag | int | beliebig, gültig ab 1 | calculated | Testtag 1 ist der Tag des ersten Besuchssatzes |

**Output Range:** Ganzzahlig, abrundende Division, kein Überlauf (die Summe bleibt unter 2^63). Ein Testtag unter 1 entsteht nur bei zurückgestellter Uhr; ein solcher Satz zählt nicht für Rückkehr-Tage (Edge Cases).
**Example:** Start am 2027-09-01 um 20:00 MESZ (`offset_min` +120) ist Testtag 1. Ein Besuch am 2027-09-02 um 00:30 MESZ liegt in UTC noch am 1. September, lokal aber am 2.: `testtag` = 2. Nach der Zeitumstellung (+60) zählt der Besuch nach der neuen Ortszeit.

### rueckkehr_tage

The rueckkehr_tage formula is defined as:

`rueckkehr_tage(N, R) = |{ testtag(b) : b ∈ Besuchssätze, build(b) ∈ R, 2 ≤ testtag(b) ≤ N }|`

Gezählt werden die *verschiedenen* Testtage mit mindestens einem Besuchsbeginn. Testtag 1, der Start, ist keine Rückkehr und zählt nicht (Entscheidung des Nutzers, 2026-11-16).

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| N | int | 2 bis 60 | data file (Klasse B; `test_tage`, Start 14) | Testdauer in Tagen (Konzept, Abbruchkriterium 4) |
| R | Menge | Teilmenge der Build-Liste | Auswertung | Builds der ausgewerteten Runde |
| rueckkehr_tage | int | 0 bis N − 1 | calculated | Tage mit Rückkehr |

**Output Range:** 0 bis N − 1, bei N = 14 also 0 bis 13. Mehrere Besuche am selben Tag zählen einmal. Ohne Besuchssatz in R ergibt sich 0.
**Example:** Besuche an allen Testtagen 1 bis 14 außer 3 und 9 ergeben 11. Kriterium 4 (mindestens 10) ist erfüllt.

### treffer und trefferquote_pm

The trefferquote_pm formula is defined as:

`treffer = [sign(sp) = sign(se)]` je Eingriffssatz mit `status` = 0 und `build` ∈ R; `trefferquote_pm = ⌊1000 · treffer_n / bewertet_n⌋`, nur wenn `bewertet_n` ≥ 1

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| sp, se | int | −3 bis +3 | calculated (Nachweis, Formel `vergleich`) | Prognose- und Ergebnis-Stufe |
| bewertet_n | int | 0 bis `eingriffe_max` | calculated | Sätze mit Status 0 in der Runde R |
| treffer_n | int | 0 bis `bewertet_n` | calculated | davon `treffer` = 1 |
| trefferquote_pm | int | 0 bis 1000 | calculated | Anteil in Promille |

**Output Range:** 0 bis 1000. Bei `bewertet_n` = 0 gilt „keine Daten“, nie 0 und keine Division. „Kaum Wirkung“ ist eine eigene Richtung: sp = +2 mit se = 0 ist kein Treffer, sp = 0 mit se = 0 ist ein Treffer (Entscheidung des Nutzers, 2026-11-16).
**Example:** 40 bewertete Eingriffe, davon 31 mit gleichem Vorzeichen, ergeben 775 ‰. Die Schwelle legt technical-director fest (Konzept, Abbruchkriterium 2); dieses GDD setzt keine.
**Nebenwerte** aus denselben Rohsätzen: `gegenrichtung_n` (`vergleich` = 2), `stufe_genau_n` (`abstand` = 0), `unvollstaendig_n` (Status 0 und `vollstaendig` = 0). Weil `sp` und `se` roh gespeichert sind, lässt sich jede andere Treffer-Definition nachträglich rechnen.

### messung_groesse

The messung_groesse formula is defined as:

`besuch_byte = 8 + 2 + 1 + 2 + 1 = 14`; `eingriff_byte = 4 + 8 · 1 = 12`; `messung_byte ≤ kopf_byte + besuche_max · besuch_byte + eingriffe_max · eingriff_byte`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| besuch_byte | int | 14 | constant | `wand_utc_s` 8, `offset_min` 2, `build` 1, `hub_pm` 2, `regionen` 1 |
| eingriff_byte | int | 12 | constant | `eingriffs_id` 4 (wie Prognose-Ablage), je 1 Byte `art`, `status`, `sp`, `se`, `vergleich`, `abstand`, `vollstaendig`, `build` |
| besuche_max | int | 128 bis 2048, Start 512 | data file (Klasse B) | Höchstzahl Besuchssätze (Regel 10) |
| eingriffe_max | int | 128 bis 2048, Start 512 | data file (Klasse B) | Höchstzahl Eingriffssätze (Regel 10) |
| builds_max | int | 4 bis 64, Start 16 | data file (Klasse B) | Höchstzahl Build-Kennungen (Regel 9) |
| weltwechsel_max | int | 4 bis 64, Start 16 | data file (Klasse B) | Höchstzahl Weltwechsel im Kopf (Edge Cases), je 12 Byte |
| kopf_byte | int | höchstens 760 | calculated | Version, Start (8 + 2), `person` (4), `letzte_id` (4), Zähler `besuche_verworfen`, `eingriffe_verworfen`, `builds_verworfen`, `weltwechsel_verworfen`, Build-Liste mit `builds_max` · höchstens 33 Byte, Weltwechsel mit `weltwechsel_max` · 12 Byte |

**Output Range:** Beim Start höchstens 760 + 512 · 14 + 512 · 12 = 14 072 Byte binär; die Textgröße regelt die Formel `lwme_groesse`.
**Example:** 14 Tage mit 4 Besuchen und 3 Eingriffen je Besuch ergeben 56 · 14 + 168 · 12 = 2 800 Byte binär; als `LWME`-Text 5 381 Byte (Formel `lwme_groesse`).
**Warum 512:** Das schlimmste Beispiel der Prognose kommt auf 168 Eingriffe in 14 Tagen (Prognose, Formel `ablage_groesse`). 512 ist gut das Dreifache und fasst auch 10 Besuche am Tag über 14 Tage (140) mehrfach. Bei 2048 wären es rund 54 KB Messdaten in jedem Platz, also unnötige Schreiblast bei jedem Platzschreiben (Spielstand `platz_takt_s`).

### lwme_groesse

The lwme_groesse formula is defined as:

`lwme_byte ≤ 368 + teil(builds_max, 35) + teil(weltwechsel_max, 21) + teil(besuche_max, 29) + teil(eingriffe_max, 42)`, mit `teil(n, w) = n · w − 1` für n ≥ 1, sonst 0

`LWME` ist kompaktes JSON ohne Leerzeichen in UTF-8, Felder in der Reihenfolge der UI Requirements. `teil` zählt n Einträge der Breite w mit Kommas dazwischen, ohne Komma nach dem letzten.

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| 368 | int | 368 | constant | Gerüst ohne Listeneinträge: Feldnamen, Klammern, `fmt`, `person` (8 Hex), `erzeugt` und `start` (je höchstens 10-stellige UTC, Offset −720), `arten` (die 6 Namen aus Regel 5, 99 Byte), `test_tage` 2-stellig, vier Zähler `verworfen` je höchstens 10-stellig |
| 35 | int | 35 | constant | Build-Eintrag: Kennung bis 32 Byte, 2 Anführungszeichen, Komma (Regel 9) |
| 21 | int | 21 | constant | Weltwechsel `[UTC 10, Position 3, Position 3]` mit Klammern und Kommas, plus Trennkomma |
| 29 | int | 29 | constant | Besuchssatz `[UTC 10, Offset 4 (−720), build 2, hub_pm 4 (1000), regionen 2]`, plus Trennkomma |
| 42 | int | 42 | constant | Eingriffssatz im ungünstigsten Fall Status 2: `[ID 10, art 1, status 1, viermal null, vollstaendig 1, build 2]`, plus Trennkomma; bei Status 0 und 3 sind es höchstens 34 |
| builds_max, weltwechsel_max, besuche_max, eingriffe_max | int | wie oben | data file (Klasse B) | Höchstzahlen aus Formel `messung_groesse` |

**Output Range:** Beim Start (16, 16, 512, 512) höchstens 368 + 559 + 335 + 14 847 + 21 503 = 37 612 Byte. An der Obergrenze aller Spannen (64, 64, 2048, 2048) sind es 149 356 Byte; der Text bleibt auch dann für Zwischenablage und Nachricht handhabbar.
**Example:** 14 Tage mit `person` „a1b2c3d4“, `erzeugt` (1 796 210 000, 60), `start` (1 795 000 000, 60), `test_tage` 14, Builds „0.3.1“ und „0.4.0“, keinen Weltwechseln, 56 gleichen Besuchssätzen (1 795 000 000, 60, 0, 500, 3), 168 gleichen Eingriffssätzen (123, 1, 0, +2, +3, +1, +1, 1, 0) und allen vier Zählern 0: genau 5 381 Byte.

**Grenzläufe.** Alle Listen leer ergeben `rueckkehr_tage` = 0 und „keine Daten“ für die Quote. Ein Offset an der Grenze (+840) verschiebt nur den Tag. Bei voller Liste wachsen nur die Zähler, die Größe bleibt bei `messung_byte`. Es gibt keine Rückkopplung, weil die Messung nie auf die Simulation wirkt.

`systems-designer`-Lens in dieser Session angewendet (kein Agent, Lean-Modus).

## Edge Cases

**Welt und Speicher**

- **If eine neue Welt die alte ersetzt** (Spielstand Regel 1): Der Abschnitt `messung` wird in den ersten Platz der neuen Welt übernommen. Im Kopf kommt ein **Weltwechsel** dazu: `wand_utc_s`, Position in der Besuchsliste und Position in der Eingriffsliste (12 Byte, höchstens `weltwechsel_max`; weitere erhöhen `weltwechsel_verworfen`). `letzte_id` wird auf 0 gesetzt, weil die neue Welt ihre IDs wieder ab 1 vergibt (Regel 6). Start, Testtage und Listen laufen weiter. Der erste Besuch der neuen Welt ist ein normaler Besuchssatz und kein neuer Testtag 1. Gemessen wird die Person, nicht die Welt (Entscheidung des Nutzers, 2026-11-16).
- **If ein Spielstand importiert wird** (Spielstand Regel 16): Es gilt die Messung aus dem importierten Block, die vorhandene wird ersetzt. Der Ersetzen-Dialog bietet schon den Export des vorhandenen Stands an, und darin reist dessen `messung` mit. So zieht die Messung beim Umzug vom Safari-Tab in die Home-Screen-App mit.
- **If Tab und App parallel gespielt werden**: Beide Speicher führen getrennte Messungen. Das Spiel führt sie nicht zusammen. Schickt eine Testperson beide Texte, zählt die Auswertung die Vereinigung der lokalen Testtage, gemessen ab dem früheren Start.
- **If Safari den Speicher des Tabs löscht**: Die Messung ist mit dem Spielstand weg, und das Spiel kann das nicht erkennen (Spielstand, Edge Cases). Abhilfe schafft nur das Testprotokoll: Der Test läuft in der Home-Screen-App, und „Messung teilen“ wird mindestens am Ende jeder Runde geschickt.
- **If der Abschnitt `messung` beim Laden eine höhere Version trägt als der Build**: Das Laden scheitert mit „Bitte aktualisieren“ (Spielstand Regel 12). Bei kleinerer Version laufen die Migrationen der Test-Messung.
- **If ein Platz älter ist als der letzte Nachweis** (Absturz nach Bereit, vor dem nächsten Platz): Messung und Nachweis-Ergebnis liegen im selben Platz, also fehlen beide. Der Nachweis rechnet nach dem Laden erneut bis Bereit, die Messung übernimmt dann. Kein Eingriffssatz geht verloren, keiner kommt doppelt.
- **If das Platzschreiben am Ende des Nachholens scheitert und der Tab vor dem nächsten bestätigten Platz endet**: Der Besuchssatz dieses Besuchs fehlt. Er lässt sich nicht neu erzeugen, weil ein Neuladen innerhalb von `besuch_pause_s` kein neues Öffnen ist (Simulationskern AC-62). Das Spiel erkennt den Verlust nicht; der Tag kann in `rueckkehr_tage` fehlen. Der Fall setzt ein gescheitertes Schreiben voraus (Spielstand Regel 10) und ist selten.
- **If das Spiel im Nachholen vor dem ersten Sicherungspunkt abstürzt** (vor `nachhol_sicherung_s` oder vor dem Ende des Nachholens): Der Besuchssatz steht in keinem Platz. Ein Neuladen innerhalb von `besuch_pause_s` ist kein neues Öffnen und erzeugt keinen neuen Satz (Simulationskern AC-62). Der Tag kann fehlen; der Verlust wird hingenommen, weil ein Nachtrag einen eigenen Speicherweg außerhalb des Platzes bräuchte.

**Übernahme**

- **If nach dem Laden gehaltene Fenster mit Ergebnis vorliegen, deren Eingriffs-IDs in der Messung fehlen** (etwa beim ersten Start eines Builds mit Test-Messung auf einem alten Stand): Beim Laden übernimmt die Messung alle gehaltenen Fenster in den Zuständen Bereit, Gesehen oder Im Logbuch, in Log-Reihenfolge; IDs ≤ `letzte_id` überspringt sie (Regel 6). Fenster, die der Nachweis schon verworfen hat, bleiben verloren.
- **If ein Fenster mit drei Eingriffen fertig wird und die Eingriffsliste nur noch einen Platz hat**: Der erste Satz in Log-Reihenfolge wird angehängt, die beiden anderen erhöhen `eingriffe_verworfen`.
- **If der Ablage-Eintrag der Prognose schon übergelaufen ist** (`ablage_max`): Der Nachweis liefert dann „ohne Prognose“ (Status 1), und `vollstaendig` ist 0.
- **If ein Fenster „nicht ermittelt“ lautet**: Jeder Eingriff bekommt Status 2 ohne `sp` und `se`. Er erscheint in der Liste, zählt aber nicht.

**Uhr**

- **If die Wanduhr hinter `start_utc_s` liegt** (Uhr zurückgestellt): Der Besuchssatz wird mit seinen echten Werten gespeichert. `testtag` liegt dann unter 1, und der Satz zählt nicht für Rückkehr-Tage. Die Test-Messung korrigiert die Uhr nicht, das regelt der Kern.
- **If die Zeitzone wechselt oder die Sommerzeit umspringt**: Jeder Besuchssatz trägt seinen eigenen Offset. Der Tag gilt nach der Ortszeit beim Besuch. Bei einer Reise nach Osten kann ein Tag übersprungen erscheinen, bei einer Reise nach Westen können zwei Besuche auf denselben Testtag fallen. Das ist gewollt, denn gemessen wird der erlebte Kalendertag.
- **If der Host keinen Offset liefert**: `offset_min` = 0. Der Tag gilt dann nach UTC.
- **If die Build-Kennung leer ist**: Die Messung speichert sie als „unbekannt“, mit eigenem Index in der Build-Liste.

**Schalter und Verhalten**

- **If `messung_aktiv` von true auf false und zurück wechselt**: In der Zeit dazwischen fehlen die Besuchssätze; sie werden nie nachgetragen. Eingriffe aus Fenstern, die beim nächsten Laden mit `messung_aktiv` = true noch gehalten werden, übernimmt die Regel beim Laden (siehe oben); ältere fehlen.
- **If eine Testperson ihre Testtage absichtlich erhöht** (die App kurz öffnen, ohne zu spielen): Das zählt als Rückkehr. Das Spiel unterscheidet das nicht, und der Test misst genau das Öffnen. Der Anteil der Besuche mit Eingriff lässt sich aus den Listen ablesen (Open Questions).

## Dependencies

Die Test-Messung hängt von fünf Systemen ab, vier davon hart; nur Investitionen und Netzstile ist weich. Dazu kommt Zeitraffer, Rückkehr, Logbuch als indirekte Abhängigkeit ohne Daten (AC-23). Kein System hängt von ihr ab. Sie ist ein reiner Leser und Endpunkt.

**Eingänge von außen (kein eigenes System)**

| Eingang | Liefert | Art |
| ---- | ---- | ---- |
| Host: Wanduhr | `wand_utc_s` beim Besuchsbeginn | hart |
| Host: Zeitzone | `offset_min` (im Web `Date.getTimezoneOffset`, Vorzeichen umgekehrt) | weich; fehlt sie, gilt 0 |
| Host: Build-Kennung | Versionstext des Exports | weich; fehlt sie, gilt „unbekannt“ |
| Host: Datei und Zwischenablage | „Als Text kopieren“, „Datei teilen“ | weich; ohne eines bleibt das andere |
| Datenwert `messung_aktiv` | Schalter (Regel 2) | hart |

**Upstream**

| System | Daten | Art | Status |
| ---- | ---- | ---- | ---- |
| Simulationskern | Signal „Öffnen“ (Regel 17, `besuch_pause_s`) | hart | Approved |
| Spielstand | Abschnitt `messung` (Regel 6) beim Sichern und Laden; Menü Spielstand; neue Welt (Regel 1); Import (Regel 16) | hart | Approved |
| Nachweis | Lesesicht je Fenster: Eingriffs-ID, Art, `sp`, `se`, `vergleich`, `abstand`, „nicht ermittelt“, Fensterzustand | hart | Approved |
| Prognose | Ablage: Flag „vollständig“ je Eingriffs-ID; über den Nachweis auch `sp` | hart (ohne Prognose gibt es keine bewerteten Sätze); fehlt ein einzelner Eintrag, gilt `vollstaendig` 0 | Approved |
| Investitionen und Netzstile | `hub_pm`, Zahl der erschlossenen Regionen | weich; fehlt es, gilt 0 | Approved |
| Zeitraffer, Rückkehr, Logbuch | keine Daten; seine Screens halten die Verbote aus AC-23 ein (keine Zähler, Quoten, Prozentzeichen oder Serien) | indirekt | Approved (Nachzug 2026-11-22) |

**Downstream:** keine im Spiel. Ausgewertet wird außerhalb des Spiels durch die Testleitung, mit den Abbruchkriterien 2 und 4 des Konzepts.

**Bidirektionalität.** Spielstand, Nachweis, Prognose und Investitionen nennen die Test-Messung schon. Der Simulationskern nennt sie seit dem Nachzug vom 2026-11-17 ebenfalls. Die Status-Einträge zur Test-Messung in diesen GDDs sind nachgezogen (Stand 2026-11-22).

**Nachzüge** (je mit Freigabe, nicht Teil dieses GDD):

1. Spielstand Regel 1: Bei einer neuen Welt wird `messung` in den neuen Platz übernommen (Edge Cases).
2. Spielstand UI Requirements: Menüpunkt „Messung teilen“ (Regel 12).
3. Systemindex Zeile 20: Depends On um Simulationskern und, weich, Investitionen und Netzstile ergänzt.

## Tuning Knobs

Alle Werte sind Klasse B (Regel 2) und stehen in der Klasse-B-Datei außerhalb der Regeldaten-Version.

| Name | Wert | Sichere Spanne | Zu hoch | Zu niedrig | Wirkt mit |
| ---- | ---- | ---- | ---- | ---- | ---- |
| `messung_aktiv` | true | true, false | — | false: keine Daten, Kriterien 2 und 4 nicht messbar | — |
| `besuche_max` | 512 | 128 bis 2048 | 14 Byte je Satz mehr Schreiblast in jedem Platz | spätere Runden gehen verloren (Regel 10) | `eingriffe_max`, Zahl der Runden |
| `eingriffe_max` | 512 | 128 bis 2048 | 12 Byte je Satz mehr Schreiblast in jedem Platz | spätere Runden gehen verloren (Regel 10) | `besuche_max`, Zahl der Runden |
| `builds_max` | 16 | 4 bis 64 | Kopf wächst um bis zu 33 Byte je Build | Builds landen in „überzählig“, ihre Runde ist nicht auswertbar | — |
| `weltwechsel_max` | 16 | 4 bis 64 | Kopf wächst um 12 Byte je Wechsel | Weltwechsel ohne Position, Zuordnung der Sätze zur Welt ungenau | — |
| `test_tage` | 14 | 2 bis 60 | wirkt nur in der Auswertung | Kriterium 4 misst kürzer als das Konzept | muss zum Konzept passen (Abbruchkriterium 4) |

## Visual/Audio Requirements

Die Test-Messung hat kein eigenes Bild auf der Karte und keinen Ton. Sie braucht ein Umriss-Icon für „Messung teilen“, Stil nach Art Bible Abschnitt 7, der noch nicht ausgearbeitet ist. Menüpunkt und Sheet folgen den Spielstand-Hinweisen: Petrol-Hoch `#184C58`, Knochenweiß-Text `#ECE4D4`, Einträge wie im Sheet „Exportieren“, nie Zinnober. Die Vorschau steht in Monospace auf Petrol-Tief `#0F3640`. „Kopiert“ erscheint wie beim Export in der Unterzeile des Eintrags, ohne Ton und ohne Haptik.

`art-director` nicht konsultiert (Lean-Modus, Meta-System ohne Kartenbild); vor der Produktion manuell prüfen.

## Game Feel

- Ein Tipp auf „Messung teilen“ zeigt das Sheet in höchstens 100 ms (AC-25), ohne „wird gerechnet“.
- Die Übernahme eines Fensters dauert höchstens 1 ms und ist im Spiel nicht spürbar.
- Sonst bleibt nur die Bestätigung „Kopiert“.
- Die Messung erzeugt nie eine Wartezeit, eine Unterbrechung oder ein Gefühl, beobachtet zu werden. Im Spiel sieht man nichts davon (Regel 11).

## UI Requirements

Die Bedienelemente liegen im unteren Drittel (Säule 2). Die Texte sind vorläufig und gehören in die UX-Spezifikation.

| Ort | Inhalt | Aktionen |
| ---- | ---- | ---- |
| Menü Spielstand | Punkt „Messung teilen“, Untertitel „Für die Testauswertung“, zwischen Importieren und Neue Welt; nur bei `messung_aktiv` | öffnet das Sheet |
| Sheet „Messung teilen“ | Satz „Für die Testauswertung. Enthält Besuchszeiten und Prognose-Vergleiche, keinen Spielstand.“, Vorschau der ersten Zeilen in Monospace | zwei Einträge wie im Sheet „Exportieren“: zuerst „Als Text kopieren“, darunter „Datei teilen“ (`otd-messung-JJJJ-MM-TT.json`); zurück über „‹ Zurück“ oder Wischen, kein Knopf „Schließen“ |

**Format `LWME` Version 1** (kompaktes JSON ohne Leerzeichen, UTF-8, ganze Zahlen, Felder in dieser Reihenfolge, Schlüssel nicht sortiert; Größe nach Formel `lwme_groesse`):

| Feld | Inhalt |
| ---- | ---- |
| `fmt` | 1 |
| `person` | 8 Hex-Zeichen, Pseudonym der Testperson (Regel 4) |
| `erzeugt` | [UTC-Sekunden, Offset-Minuten] beim Teilen |
| `builds` | Liste der Build-Kennungen, der Index ist der Wert `build` |
| `arten` | feste Liste der 6 Eingriffs-Arten in der Reihenfolge von Regel 5; der Index (eine Stelle) ist der Wert `art` |
| `test_tage` | N |
| `start` | [`start_utc_s`, `start_offset_min`] |
| `weltwechsel` | [[UTC, Position Besuche, Position Eingriffe], …] |
| `besuche` | [[`wand_utc_s`, `offset_min`, `build`, `hub_pm`, `regionen`], …] |
| `eingriffe` | [[`eingriffs_id`, `art`, `status`, `sp`, `se`, `vergleich`, `abstand`, `vollstaendig`, `build`], …]; bei Status 1 und 2 stehen `sp`, `se`, `vergleich` und `abstand` als `null`, bei Status 3 wie bei Status 0 |
| `verworfen` | {`besuche`, `eingriffe`, `builds`, `weltwechsel`} |

Das Sheet zeigt keine Zusammenfassung, keine Zahl außerhalb der Vorschau und keine Quote.

> **📌 UX Flag — Test-Messung**: Dieses System hat UI-Anforderungen. In der Pre-Production mit `/ux-design` einen UX-Spec für das Menü Spielstand und das Sheet „Messung teilen“ anlegen, bevor Epics entstehen.

## Cross-References

| Stelle hier | Quelle | Was | Status |
| ---- | ---- | ---- | ---- |
| Regel 3 | Simulationskern Regel 17, AC-40, AC-62 | Besuchsbeginn, `besuch_pause_s` | vorhanden |
| Regel 1 | Simulationskern AC-02 | keine Wanduhr im Kern | vorhanden |
| Regeln 5 und 7, Formel `trefferquote_pm` | Nachweis Regel 12, Formel `vergleich`, Interactions | `sp`, `se`, `vergleich`, `abstand`, „nicht ermittelt“, Lesesicht | vorhanden |
| Regel 5 | Prognose Regeln 12 und 13 | Flag „vollständig“, `ablage_max` | vorhanden |
| Regel 3 | Investitionen und Netzstile Regel 17, Formel Stilmaß | `hub_pm`, Regionen | vorhanden |
| Regeln 8 und 13, Edge Cases | Spielstand Regeln 1, 6, 12, 15, 16 | Abschnitt `messung`, neue Welt, Migration, Export, Import | vorhanden |
| Formeln `rueckkehr_tage`, `trefferquote_pm` | Game Concept, Abbruchkriterien 2 und 4, MVP-Punkt 13 | 14 Tage, mindestens 10 Tage, Schwelle durch technical-director | vorhanden |
| Dependencies | Simulationskern Dependencies | nennt Test-Messung | vorhanden |

## Acceptance Criteria

**Doubles:** Fake-Uhr (UTC und Offset), Fake-Speicher (Spielstand), `NW-Double` (Lesesicht des Nachweises mit steuerbaren Fenstern), `PG-Double` (Ablage), `INV-Double` (`hub_pm`, Regionen), Build-Kennung als Parameter. Alle Tests sind deterministisch.

### Logik-Einheitstests: `tests/unit/test-messung/` (deterministisch)

- **AC-1** (Regel 1, Rückwirkung) **GIVEN** das Standardszenario des Kerns, einmal mit `messung_aktiv` true und einmal false, **WHEN** beide 3 Besuche mit je 2 Eingriffen bis zum dritten Fensterende laufen, **THEN** sind die Prüfsumme des Simulationszustands an jedem Fensterende, das Log und das Journal in beiden Läufen bytegleich.
- **AC-2** (Regel 1, Scan) **GIVEN** die GDScript-Dateien der Test-Messung, **WHEN** der Architektur-Scan läuft, **THEN** findet er 0 Aufrufe von `KommandoPort` und 0 Aufrufe von Log-, Journal- oder Zustandsschreibern des Kerns. Aufrufe von `LesesichtPort.log_lesen` sind erlaubt und werden als Lesen gezählt (ADR-0007, Abschnitt 4).
- **AC-3** (Regel 2) **GIVEN** `messung_aktiv` = false und ein vorhandener Abschnitt `messung`, **WHEN** 3 Besuche beginnen und ein Fenster Bereit wird, **THEN** ist `messung` bytegleich wie vorher, und das Menü Spielstand enthält keinen Punkt „Messung teilen“.
- **AC-4** (Regel 3) **GIVEN** Fake-Uhr bei 1 795 000 000, Offset +60, Build „0.3.1“, `hub_pm` 500 und 3 Regionen, **WHEN** der Tab nach einer Pause von `besuch_pause_s` − 1 beziehungsweise `besuch_pause_s` Sekunden wieder sichtbar wird, **THEN** entsteht im ersten Fall kein Besuchssatz, im zweiten genau einer mit (1 795 000 000, 60, Index von „0.3.1“, 500, 3).
- **AC-5** (Regel 4) **GIVEN** eine leere Messung, **WHEN** zwei Besuche beginnen, **THEN** sind `start_utc_s` und `start_offset_min` gleich den Werten des ersten Satzes, und der zweite Besuch ändert sie nicht.
- **AC-6** (Regeln 5 und 7) **GIVEN** im `NW-Double` ein Fenster mit E1 (`takt_setzen`, sp +2, se +3, vergleich +1, abstand +1), E2 (`linie_kaufen`, vergleich 9), E3 („nicht ermittelt“) und im `PG-Double` E1 mit `vollstaendig` 1, **WHEN** das Fenster Bereit wird, **THEN** stehen genau drei Eingriffssätze in Log-Reihenfolge: E1 mit Status 0, genau diesen Werten und `vollstaendig` 1, E2 mit Status 1 und E3 mit Status 2, beide ohne `sp` und `se`.
- **AC-7** (Regel 5) **GIVEN** ein Fenster, in dem die KI-Reederei 4 Kommandos mit ID 0 gab und der Spieler keines, **WHEN** es Bereit wird, **THEN** entsteht kein Eingriffssatz.
- **AC-8** (Regel 6) **GIVEN** ein übernommenes Fenster mit 2 Eingriffen, **WHEN** neu geladen wird und dasselbe Fenster erneut Bereit meldet, **THEN** bleibt die Zahl der Eingriffssätze 2.
- **AC-9** (Regel 8) **GIVEN** zwei Plätze, die sich nur in `messung` unterscheiden, **WHEN** beide geschrieben werden, **THEN** sind ihre Prüfsummen des Simulationszustands gleich und ihre Datenprüfsummen verschieden.
- **AC-10** (Regel 9) **GIVEN** `builds_max` = 16 und eine leere Kennung als erster Build, **WHEN** danach Besuche mit 17 weiteren verschiedenen Build-Kennungen beginnen, **THEN** steht der erste Build als „unbekannt“ in der Liste, die Liste hält 15 echte Einträge und „überzählig“ auf Index 15, die Sätze ab dem 15. weiteren Build tragen Index 15, kein Satz eines späteren Builds trägt den Index eines echten Builds, und `builds_verworfen` steht auf 3.
- **AC-11** (Regel 10, Grenze) **GIVEN** `besuche_max` = 512 und 512 Besuchssätze, **WHEN** der 513. Besuch beginnt, **THEN** bleibt die Liste bei 512, der erste Satz ist unverändert, und `besuche_verworfen` steht auf 1. **GIVEN** `eingriffe_max` = 512 und 511 Eingriffssätze, **WHEN** ein Fenster mit 3 Eingriffen Bereit wird, **THEN** kommt der erste dazu, und `eingriffe_verworfen` steht auf 2.
- **AC-12** (Formel `testtag`) **GIVEN** Start bei 2027-09-01 18:00:00 UTC mit Offset +120, **WHEN** Besuche bei 2027-09-01 21:59:59 UTC (+120), 2027-09-01 22:00:00 UTC (+120) und 2027-10-31 23:30:00 UTC (+60) beginnen, **THEN** sind die Testtage 1, 2 und 62. Ein Besuch bei 2027-09-01 17:00:00 UTC (+120) hat Testtag 1, einer bei 2027-08-31 21:00:00 UTC (+120) Testtag 0.
- **AC-13** (Formel `messung_groesse`, Grenze) **GIVEN** volle Listen (512 und 512), 16 Build-Kennungen zu je 32 Byte und 16 Weltwechsel, **WHEN** `messung` kodiert wird, **THEN** ist er höchstens 14 072 Byte groß.
- **AC-13b** (Formel `lwme_groesse`, Grenze und typischer Fall) **GIVEN** eine Messung mit 16 Build-Kennungen aus je 32 Byte „x“, 16 Weltwechseln (9 999 999 999, 512, 512), 512 Besuchssätzen (9 999 999 999, −720, 15, 1000, 12), 512 Eingriffssätzen mit Status 2 (ID 4 294 967 295, `art` 5, `vollstaendig` 1, `build` 15), `person` „a1b2c3d4“, `erzeugt` und `start` (9 999 999 999, −720), `test_tage` 60 und allen vier Zählern 2 147 483 647, **WHEN** „Messung teilen“ den Text baut, **THEN** ist er genau 37 612 Byte lang. **GIVEN** genau die Werte aus dem Beispiel der Formel `lwme_groesse` (`person` „a1b2c3d4“, `erzeugt` (1 796 210 000, 60), `start` (1 795 000 000, 60), `test_tage` 14, Builds „0.3.1“ und „0.4.0“, keine Weltwechsel, 56 Besuchssätze (1 795 000 000, 60, 0, 500, 3), 168 Eingriffssätze (123, 1, 0, +2, +3, +1, +1, 1, 0), alle Zähler 0), **THEN** ist er genau 5 381 Byte lang.

### Auswertung: `tests/unit/test-messung/` gegen das Werkzeug in `tools/test-messung/`

- **AC-14** (Formel `rueckkehr_tage`) **GIVEN** eine `LWME`-Fixture mit Besuchen an den Testtagen 1, 1, 2, 4 bis 8 und 10 bis 14, dazu ein Besuch mit Testtag 0 und einer mit Testtag 15, N = 14, **WHEN** das Werkzeug läuft, **THEN** gibt es 11 aus. Mit Besuchen nur an Testtag 1 gibt es 0 aus, ohne Besuchssatz in der Runde ebenfalls 0.
- **AC-15** (Formel `trefferquote_pm`, Grenzen) **GIVEN** Fixtures mit (a) 0 bewerteten Sätzen, (b) einem Satz sp +2, se 0, (c) einem Satz sp 0, se 0, (d) 40 bewerteten Sätzen, davon 31 mit gleichem Vorzeichen, **WHEN** das Werkzeug läuft, **THEN** meldet es (a) „keine Daten“ ohne Zahl, (b) 0 ‰, (c) 1000 ‰, (d) 775 ‰. Zusätzliche Sätze mit Status 1 oder 2 ändern keine dieser Ausgaben.
- **AC-16** (Runden) **GIVEN** eine Fixture mit den Builds „0.3.1“ und „0.4.0“, **WHEN** das Werkzeug je Runde auswertet, **THEN** gibt es Rückkehr-Tage, Quote und die Nebenwerte `gegenrichtung_n`, `stufe_genau_n` und `unvollstaendig_n` für jeden Build getrennt aus.
- **AC-17** (Edge Case Tab und App) **GIVEN** zwei Fixtures mit derselben `person`-Kennung und überlappenden Tagen sowie eine dritte mit anderer Kennung, **WHEN** das Werkzeug beide liest, **THEN** zählt es für die gemeinsame Kennung die Vereinigung der lokalen Testtage, gemessen ab dem früheren Start, und wertet die dritte getrennt aus.

### Integration: `tests/integration/test-messung/` (deterministisch)

- **AC-18** (Edge Case neue Welt) **GIVEN** eine Messung mit 20 Besuchs- und 30 Eingriffssätzen, darunter E5, **WHEN** der Spieler eine neue Welt bestätigt und dort ein Eingriff mit ID 5 ein Fenster abschließt, **THEN** sind alle 50 Sätze erhalten, im Kopf steht ein Weltwechsel mit den Positionen 20 und 30, der Start ist unverändert, beim Übergang der neuen Welt nach Live kommt genau ein Besuchssatz dazu (Position 20), und der neue E5 wird übernommen.
- **AC-19** (Regel 13, Import) **GIVEN** Gerät A mit Messung M_A und Gerät B mit Messung M_B, **WHEN** A exportiert und B den Block importiert und ersetzt, **THEN** ist `messung` auf B bytegleich M_A.
- **AC-20** (Edge Case Absturz) **GIVEN** ein Fenster wird Bereit und die Messung übernimmt, **WHEN** der Tab vor dem nächsten bestätigten Platz abstürzt und neu lädt, **THEN** steht nach dem erneuten Bereit jeder Eingriff dieses Fensters genau einmal in der Liste.
- **AC-21** (Edge Case alter Stand) **GIVEN** ein Platz ohne Abschnitt `messung` mit 3 gehaltenen Fenstern in den Zuständen Bereit, Gesehen und Im Logbuch, und `zuletzt_aktiv` liegt mindestens `besuch_pause_s` zurück, **WHEN** ein Build mit Test-Messung lädt, **THEN** enthält die Messung die Eingriffe aller 3 Fenster in Log-Reihenfolge und genau einen Besuchssatz.
- **AC-22** (Edge Cases Uhr) **GIVEN** Start bei T, **WHEN** ein Besuch bei T − 86 400 beginnt, **THEN** wird der Satz mit seinen echten Werten gespeichert, und das Werkzeug zählt ihn nicht. **GIVEN** der Host liefert keinen Offset, **WHEN** ein Besuch beginnt, **THEN** ist `offset_min` 0.

- **AC-26** (Regel 3, Sicherung) **GIVEN** eine Welt, deren letzter Besuch 1 Tag zurückliegt, und ein Fake-Speicher, der beim Verstecken nicht schreibt, **WHEN** die App geöffnet, nach 30 s sichtbarer Zeit ohne Eingriff geschlossen und danach neu geladen wird, **THEN** enthält die Messung den Besuchssatz dieses Besuchs.

- **AC-27** (Regel 3, Auslöser) **GIVEN** ein leerer Speicher, **WHEN** der Spieler eine neue Welt anlegt und der Kern nach Live geht, **THEN** steht genau ein Besuchssatz, und `start_utc_s` ist gesetzt; mit `vorlauf_s` 9 750 tragen beide den Zeitpunkt der Bestätigung. **GIVEN** ein Importblock, dessen `zuletzt_aktiv` weniger als `besuch_pause_s` zurückliegt, **WHEN** er geladen ist, **THEN** kommt genau ein Besuchssatz dazu. **GIVEN** ein Importblock, nach dem der Kern beim Laden ein Öffnen meldet, **THEN** kommt ebenfalls genau ein Besuchssatz dazu, nicht zwei.

### UI: Web-Build hochkant 390 × 844, Playwright (`playwright@claude-plugins-official`), Screenshots in `production/qa/evidence/`

- **AC-23** (Regel 11) **GIVEN** eine Welt mit 10 Besuchen und 20 Eingriffen, **WHEN** Karte, Rückkehr-Ansicht, Logbuch, Menü Spielstand und das Sheet „Messung teilen“ geöffnet werden, **THEN** zeigt kein Bildschirm einen Tageszähler, eine Quote, ein Prozentzeichen oder eine Serie, und in der Texttabelle enthält außer `menue.messung_teilen`, `menue.messung_teilen.untertitel`, `messung.sheet.titel`, `messung.sheet.satz`, `messung.kopieren`, `messung.datei_teilen` und `messung.kopiert` kein Schlüssel das Wort `messung`.
- **AC-24** (Regel 12) **GIVEN** das Menü Spielstand, **WHEN** „Messung teilen“ und dann „Als Text kopieren“ getippt werden, **THEN** liegt in der Zwischenablage gültiges JSON mit `fmt` 1 und den Feldern aus den UI Requirements, ohne die Schlüssel `log` und `verwaltung` und ohne einen Zustandsabschnitt. „Datei teilen“ bietet `otd-messung-JJJJ-MM-TT.json` an.

### Messung auf dem Referenzgerät iPhone 18 Pro

- **AC-25** (Budget) **GIVEN** volle Listen, **WHEN** „Messung teilen“ geöffnet wird, **THEN** steht der Text in höchstens 100 ms, und die Übernahme eines Fensters mit 3 Eingriffen kostet höchstens 1 ms. Messverfahren: Build-Profiler, 3 Warmläufe, danach 20 Läufe; die Grenze gilt für das Maximum der 20 Läufe, der Median wird mit berichtet. Ein Lauf der Übernahme umfasst 100 Übernahmen auf je frischem Stand; es zählt die Laufdauer geteilt durch 100, weil 1 ms unter der Messschwelle liegt (ADR-0008 §7).
- **AC-28** (Regel 7, Cross-Review S3-b) **GIVEN** ein Fenster mit E1 `takt_setzen` bei `t_i` = T, einem `kai_kaufen` bei T + 600 und E2 `grundsatz_setzen` bei T + 1 200, beide mit vollständigem Abschluss, **WHEN** das Fenster Bereit wird, **THEN** hat E1 Status 3 mit `sp`, `se`, `vergleich` und `abstand` wie der Nachweis, E2 Status 0, der Kauf Status 1, und `trefferquote_pm` zählt nur E2. Ein `schiff_kaufen` bei T − 60 ändert nichts.

**Abdeckung (qa-lead-Lens, in dieser Session angewendet):** Jede Regel 1 bis 13 und jede Formel hat mindestens ein AC; Regel 3 zusätzlich AC-26 für die Sicherung. Die Edge Cases Safari-Löschung und absichtliches Öffnen sind nicht automatisierbar; sie gehören ins Testprotokoll (Open Questions).

## Open Questions

| # | Frage | Wer | Bis |
| ---- | ---- | ---- | ---- |
| 1 | Spielstand Regel 1 übernimmt `messung` bei neuer Welt; Menüpunkt „Messung teilen“ | game-designer | erledigt (Nachzug 2026-11-17) |
| 2 | Simulationskern nennt die Test-Messung in Dependencies | game-designer | erledigt (Nachzug 2026-11-17) |
| 3 | Schwelle der Trefferquote für Kriterium 2 | technical-director | vor Prüfpunkt C |
| 4 | Testprotokoll: Home-Screen-App, „Messung teilen“ am Ende jeder Runde, Hinweis „unaufgefordert“ (eigene Erinnerung erlaubt, keine Bitte der Testleitung); ab der dritten Runde beginnt jede Runde in einem leeren Speicher (Regel 10) | qa-lead | vor Prüfpunkt C |
| 5 | Besuche ohne Eingriff: Gilt ein Öffnen ohne Eingriff als Rückkehr? Vorerst ja; die Auswertung meldet den Anteil daneben | game-designer, qa-lead | vor Prüfpunkt C |
| 6 | Datenschutz: Der Text enthält Zeitstempel der Besuche. Einwilligung der Testenden im Testprotokoll | producer | vor Prüfpunkt C |
| 7 | Quelle der Build-Kennung: Der Export muss einen Versionstext setzen | devops-engineer | vor dem ersten Test-Build |
| 8 | Machbarkeit nicht gegen die Engine geprüft: kein `docs/engine-reference/godot/modules/core.md`, kein importiertes `VERSION.md`, keine ADRs | technical-director | `/setup-engine` bzw. `/create-architecture` |
| 9 | Icon „Messung teilen“ | art-director | mit Art Bible Abschnitt 7 |
