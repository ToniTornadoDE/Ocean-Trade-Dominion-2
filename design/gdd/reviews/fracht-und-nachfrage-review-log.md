# Review-Log: Fracht und Nachfrage

## Review — 2026-11-12 — Verdict: NEEDS REVISION
Review mode: lean · Workflow: standard
Scope signal: L (sieben Formeln, vier harte Abhängigkeiten, Wegplan über mehrere Systeme; vor der Sprintplanung vom producer prüfen lassen)
Specialists: keine (Lean-Modus, Einzelanalyse)
Blocking items: 2 | Recommended: 6
Summary: Das GDD ist vollständig und genau. Alle nachgerechneten Beispiele und AC-Tabellen stimmen: ziel, menge, abstand_s, wachstum, Welle, Budget 130, Wegplan WP, Lesesicht und Rundung im Panel. Zwei innere Widersprüche verhindern die Freigabe. Erstens verbietet AC-44 jede Ganzzahldivision außerhalb von `rund_div`, mehrere Formeln brauchen aber abrundende Division. Zweitens nennt Formulas `abstand_s` ein „erlaubtes“ Band für `auf_eff` von 18 bis 1260 TEU je Tag, das die eigenen Startdaten, das Wachstum und der Faktor überschreiten. Beide Mängel sind klein und lassen sich prüfbar beheben. Dazu kommt eine Lücke im Spielablauf: eigene Ladung an Linien ohne Schiffe ist dauerhaft gebunden.
Prior verdict resolved: First review
Completeness: 6/6 Pflichtabschnitte bei `standard` (Overview, Detailed Design, Formulas, Edge Cases, Dependencies, Acceptance Criteria). Player Fantasy und Tuning Knobs fehlen; bei `standard` ist das nur eine Empfehlung.
Dependency graph: simulationskern.md, weltdaten.md, liniennetz-und-takt.md und schiffe-und-reisen.md sind vorhanden. Wirtschaft und Abrechnung, Engpass und Grundsätze, Ereignisse (klein), KI-Reederei, Karte und Netzdarstellung, Prognose und Nachweis sind noch nicht entworfen; das GDD führt sie als „nicht entworfen“.
Registry values: Gesucht wurden alle 32 Registry-Namen (Muster mit `[_ ]`); 52 Treffer. Kein Widerspruch: `deckel_teu` 600, `teu_je_punkt` 120, `anziehung_summe` 1000, `nachfrage_faktor` 250 bis 3000, `fracht_ereignisse_tag` höchstens 433, `kuestenfrachter.kapazitaet` 120.
Findings:
- [BLOCKING] Formulas / AC-44: AC-44 verbietet `/` auf Ganzzahlen außerhalb von `rund_div`. Diese Formeln brauchen aber abrundende Division: `tag = jetzt div 86400` (Anziehung), `stufen = (menge_max − menge_min) / schritt + 1` und `m_mittel = (menge_min + menge_max) / 2`. Das gilt auch für die Skala der Karte, `punkte = wartend div teu_je_punkt`. Mit `rund_div` stattdessen läge der Tageswechsel der Welle bei 12:00 Weltzeit, und AC-57 bekäme bei 119 TEU 1 Punkt statt 0. Bei ungerader Summe ist die Rundung von `m_mittel` nicht festgelegt. Der Simulationskern definiert keine Abrundungshilfe. Behebung: abrundende Division für nicht negative Operanden an den genannten Stellen ausdrücklich erlauben, etwa mit einer benannten Hilfsfunktion; AC-44 entsprechend ändern; die Rundung von `m_mittel` festlegen oder die Regeldaten auf eine gerade Summe beschränken.
- [BLOCKING] Formulas `abstand_s`: Der Satz „erlaubt ist darum nur … beim Start 18 bis 1260 TEU je Tag“ widerspricht dem GDD selbst. Dagegen stehen: die Variablentabelle (`auf_eff` 0 bis 4200), das Wachstum auf das Doppelte (Schanghai 1400 und Singapur 1280, so in `fracht_ereignisse_tag` und AC-55), ein Faktor von 3000, AC-8 (Zeilen 2000, 17 und 10), der Edge Case `aufkommen` 0 sowie AC-10. Wer das „erlaubt“ als Ladeprüfung baut, weist `R0` ab. Für das Spiel heißt das: Ab etwa Tag 13 bringt mehr Aufkommen in Schanghai und Singapur nichts mehr, und ein Faktor über 1× wirkt dort kaum. Behebung: die Klemme als festgelegtes Verhalten beschreiben und das Band als Hinweis für die Abstimmung, nicht als Prüfung; oder `T_min_s` so senken, dass doppeltes Aufkommen mal 3 nicht klemmt; die Wahl in Formulas und AC-8 festhalten.
- [RECOMMENDED] Detailed Design Regeln 7 und 8: Eigene Ladung an einer Linie ohne Schiffe bleibt dauerhaft gebunden. Regel 8 zählt die Linie als Weg, Regel 7 lässt den Besitz bestehen. Die Ladung blockiert den Deckel (Hafen, Ziel) am Umstieghafen, die KI kann sie nie laden, und die Karte zeigt sie als gefüllten Punkt („mit Weg“), obwohl kein Schiff sie holt. Kein Edge Case deckt das ab. Behebung: eine Regel festlegen, etwa die Rückgabe an die Welt nach einer Frist oder wenn die Linie keine Schiffe hat, oder die Frage ausdrücklich an Engpass und Grundsätze oder KI-Reederei übergeben.
- [RECOMMENDED] Detailed Design Regel 8: Der Wegplan entscheidet Gleichstände nicht vollständig. Bei gleicher Linienzahl, gleicher Distanz und gleicher erster Linie, aber anderer Richtung oder anderem Ausstiegshafen (zum Beispiel ein Umstieg über beide Enden einer Pendellinie), legt nichts das Ergebnis fest. Behebung: weitere Regeln für Gleichstand, etwa kleinere Kennung des Ausstiegshafens und dann `hin` vor `rueck`; dazu festlegen, dass Distanz die Strecke entlang der Hafenfolge der Linie meint.
- [RECOMMENDED] Detailed Design Regel 14 / UI Requirements: Die Lesesicht liefert nicht alles, was das Panel braucht. Es fehlen die Aufteilung eigen, Welt und fremd je Hafen, die erste Linie je Ziel („über L…“) und die heute abgelieferten eigenen TEU je Hafen mit Rücksetzen um 00:00. Offen ist auch, ob dieser Tageszähler in den Zustand `fracht` gehört (AC-45 nennt ihn nicht). AC-65 und AC-66 prüfen Daten, die Regel 14 nicht zusagt.
- [RECOMMENDED] Dependencies: Gegenstücke nachziehen, bevor die Implementierung beginnt. Liniennetz und Takt (freigegeben) muss das Signal bei Anlegen, Ändern und Auflösen zusagen; Schiffe und Reisen muss das `FN-Double` ersetzen. Die Aussage „im Systemindex fehlt die Kante“ (Zeile 257 und Open Questions) ist veraltet: Zeile 4 des Index und die Designreihenfolge nennen Liniennetz und Takt schon. Die Aussage sollte korrigiert oder genauer gefasst werden.
- [RECOMMENDED] Player Fantasy und Tuning Knobs (Empfehlung bei `standard`): Game Feel deckt das gewünschte Gefühl teilweise ab. Die Stellschrauben stehen verstreut in den Variablentabellen. Eine gesammelte Tabelle mit sicheren Bereichen und ihrer Wirkung im Spiel würde den Zeitraffertest bei Prüfpunkt A erleichtern.
- [RECOMMENDED] Summary und Overview: „Nachfrage wächst täglich … das Netz bleibt nie fertig“ gilt nur bis etwa Tag 15. Dann stehen alle Häfen bei `aufkommen_max`, und nur die Wellen (±15 bis 25) wandern weiter. Für den 14-Tage-Test passt das; die Aussage sollte aber eingeschränkt werden, bis die zweite Wachstumsphase (Open Questions) entschieden ist.
- [NICE-TO-HAVE] Formulas Startwerte (Zeile 198): „Küstenfrachter etwa 440 TEU je Richtung und Tag“ nennt keine Quelle. Nachgerechnet mit `reise_s` und `liegezeit_s` aus Schiffe und Reisen bei 65 sm ergeben sich etwa 420; die Formel sollte genannt werden.
- [NICE-TO-HAVE] Formulas `fracht_ereignisse_tag`: Die Herkunft des Anteils 7800 sollte genannt werden: 26 000 `ereignisse_pro_tag` mal (1000 − 700) ‰ nach Schiffe und Reisen.
- [NICE-TO-HAVE] AC-15: Die Zeilen mit P 28 tragen den Vermerk „GDD-Beispiel“, das Beispiel in Formulas nutzt aber P 34 (Tage 8, 9, 17).
- [NICE-TO-HAVE] AC-66: Die Formulierung „an einem Tag … einmal um 23:59 und einmal um 00:01 des Folgetags“ widerspricht sich; besser „an zwei aufeinanderfolgenden Tagen“.
Reviewed-Content-Hash: design/gdd/fracht-und-nachfrage.md 2ea1ba5fccea5f4b7ff0ef91ba3f902fb6167897
Reviewed-Content-Hash: design/registry/entities.yaml a56f134db80ed5e54e1ea6b386f53b0337af96d8
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md a63d8fba9b7142eeb43791f061e2e1533c429b43
Reviewed-Content-Hash: design/gdd/simulationskern.md f38cd93b294edfef2a97bb58f8d52fd2561ac505
Reviewed-Content-Hash: design/gdd/weltdaten.md 701795a486bd8814b83d4d20f8528d047e537b38
Reviewed-Content-Hash: design/gdd/schiffe-und-reisen.md 46f38a2bcb5844e8918df6c65f022957b298f505
Reviewed-Content-Hash: design/gdd/liniennetz-und-takt.md 2e92f3ff36998270ea450b3ef8da8192f1d8ee9b
Reviewed-Content-Hash: design/gdd/game-concept.md 98d0284e299bc6f2b405dd07c9215d154bf7f965
Reviewed-Content-Hash: design/gdd/systems-index.md 9a46baf4fb6fd3ad56f4b2cb3ef85a0c06798e03

## Überarbeitung — 2026-11-12 — kein Review
Beide Blocker und alle sechs Empfehlungen umgesetzt (Entscheidungen des Nutzers):
- Blocker 1: `ab_div(a, b)` (abrundend, a ≥ 0, b > 0) für Spieltag, `stufen` und Frachtpunkte; `m_mittel = rund_div(menge_min + menge_max, 2)`; Regel 12 und AC-44 angepasst; neues AC-72.
- Blocker 2: `T_min_s` 2400 auf 2160, doppeltes Aufkommen klemmt nicht mehr; die Klemme ist als festgelegtes Verhalten beschrieben, das Band nur als Abstimmungshinweis. `E_fracht` 257 bei 2×, höchstens 481; AC-8, AC-55, AC-56 (962 = 2 · 481) und Registry `fracht_ereignisse_tag` [1, 481] angepasst.
- Linie ohne Schiffe: nur bediente Linien zählen als Weg (Regel 8); neue Regel 15 `linie_bedient(linie, bedient)`, gerufen von Schiffe und Reisen (dort Regel 4, Interactions, Dependencies, `FN-Double` nachgezogen); zwei neue Edge Cases; AC-26, AC-27, AC-53 angepasst, neue AC-69 und AC-70.
- Wegplan-Gleichstand: Distanz entlang der Hafenfolgen, danach kleinere Kennung des Ausstiegshafens; Fixture `WG`, neues AC-71.
- Lesesicht: Aufteilung Welt und Besitzer, erste Linie je Ziel, Tageszähler je Besitzer und Zielhafen im Zustand mit Rücksetzen um 00:00; AC-41, AC-45 angepasst, neues AC-73.
- Signale korrigiert („Ändern“ gestrichen), veraltete Aussage zur Index-Kante ersetzt, Nachzug-Zeile in Open Questions entfernt.
- Tuning Knobs als neuer Abschnitt; Summary und Overview nennen das Ende des Wachstums bei etwa Tag 15.
- Kleinigkeiten: 440 auf etwa 420 TEU mit Formel, Herkunft des Anteils 7800, AC-15 Vermerke, AC-66 „zwei aufeinanderfolgende Tage“.
Status: In Review. Nächster Schritt: genau ein Re-Review in einer frischen Session.

## Review — 2026-11-12 — Verdict: APPROVED
Review mode: lean · Workflow: standard
Scope signal: L (sieben Formeln, vier harte Abhängigkeiten, Wegplan über mehrere Systeme; vor der Sprintplanung vom producer prüfen lassen)
Specialists: keine (Lean-Modus, Einzelanalyse)
Blocking items: 0 | Recommended: 6
Summary: Re-Review nach der Überarbeitung; das einzige erlaubte Re-Review dieses GDD. Beide Blocker sind behoben: `ab_div` ist definiert, auf drei Stellen begrenzt und in AC-44 und AC-72 prüfbar; die Klemme bei `abstand_s` ist festgelegtes Verhalten, und mit `T_min_s` 2160 klemmt doppeltes Aufkommen nicht. Alle Formeln, Beispiele und AC-Tabellen sind neu nachgerechnet und stimmen (unter anderem AC-1, AC-8, AC-13, AC-15, AC-16, AC-19, AC-20, AC-25, AC-26, AC-55 mit 130 und 257, AC-58, AC-65, AC-71, AC-72). Es bleiben sechs Empfehlungen ohne Blocker; sie lassen sich ohne neuen Lauf beheben. Die Freigabe auf Approved entscheidet der Nutzer.
Prior verdict resolved: Yes. Blocker 1 erledigt (Formulas Einleitung, Regel 12, AC-44, AC-72; `m_mittel` mit `rund_div`, Hälfte nach oben). Blocker 2 erledigt (Formulas `abstand_s`, AC-8, AC-55, AC-56, Registry `fracht_ereignisse_tag` [1, 481]); ein Satz im selben Absatz ist nach dem Wachstum ungenau, siehe Empfehlung 1. Empfehlungen: Linie ohne Schiffe erledigt (Regeln 8 und 15, zwei Edge Cases, AC-69, AC-70; Gegenstück in Schiffe und Reisen Regel 4 vorhanden). Wegplan-Gleichstand erledigt (Regel 8, Fixture `WG`, AC-71). Lesesicht erledigt (Regeln 13 und 14, AC-41, AC-45, AC-73). Gegenstücke: Liniennetz und Takt sagt `linie_angelegt` und `linie_aufgeloest` zu, Schiffe und Reisen ruft `linie_bedient`; die Cross-References sind aber nicht nachgezogen (Empfehlung 2). Tuning Knobs ergänzt; Player Fantasy fehlt weiter (Empfehlung bei `standard`). Summary und Overview nennen das Ende des Wachstums bei Tag 15. Alle vier Kleinigkeiten erledigt.
Completeness: 6/6 Pflichtabschnitte bei `standard` (Overview, Detailed Design, Formulas, Edge Cases, Dependencies, Acceptance Criteria). Tuning Knobs vorhanden. Player Fantasy fehlt; Game Feel deckt das Gefühl teilweise ab. Bei `standard` ist das nur eine Empfehlung.
Dependency graph: simulationskern.md, weltdaten.md, liniennetz-und-takt.md und schiffe-und-reisen.md sind vorhanden. Wirtschaft und Abrechnung, Engpass und Grundsätze, Ereignisse (klein), KI-Reederei, Karte und Netzdarstellung, Prognose und Nachweis sind noch nicht entworfen; das GDD führt sie als „nicht entworfen“ und kennzeichnet die betroffenen ACs als „vorläufig“.
Registry values: Gesucht wurden alle 32 Registry-Namen (Muster mit `[_ ]`, ohne Groß- und Kleinschreibung); 62 Zeilen. Kein Widerspruch: `deckel_teu` 600, `teu_je_punkt` 120, `anziehung_summe` 1000, `nachfrage_faktor` 250 bis 3000, `fracht_ereignisse_tag` [1, 481] mit 130 und 257, `kuestenfrachter.kapazitaet` 120, `rund_div` wie im Simulationskern.
Findings:
- [RECOMMENDED] Formulas `abstand_s` (Output Range): Der Satz „Mit den Startwerten klemmt doppeltes Aufkommen nie; nur ein `nachfrage_faktor` über 1000 ‰ an Schanghai, Singapur, Rotterdam oder Hamburg kann oben klemmen“ gilt nur für das Aufkommen von Tag 0. Bei doppeltem Aufkommen und f bis 3000 klemmen 9 von 12 Häfen über 1400 TEU je Tag, alle außer Buenos Aires, Dakar und Perth; Schanghai klemmt bei jedem f über 1000. Behebung: die Bedingung als `auf_eff` > 1400, also f > 1 400 000 / `aufkommen`, angeben und die Hafenliste streichen.
- [RECOMMENDED] Cross-References: Die Zeilen zu Liniennetz und Takt und zu Schiffe und Reisen sagen noch „vorhanden, Nachzug offen“ und „Signal bei Änderung“. Das widerspricht Dependencies („genannt“), der Überarbeitung („Ändern“ gestrichen) und den Nachbar-GDDs, die beide Gegenstücke führen. Behebung: Status auf „vorhanden“, „Signal bei Änderung“ durch `linie_angelegt`, `linie_aufgeloest` ersetzen, bei Schiffe und Reisen Regel 4 und `linie_bedient` ergänzen.
- [RECOMMENDED] Detailed Design Regeln 8 und 15 / AC-53: Beim Auflösen einer Linie kommen zwei Signale im selben Kommando. Liniennetz meldet `linie_aufgeloest`; Schiffe und Reisen macht nach seiner Regel 16 Schiffe unzugeteilt oder ausscheidend, `schiffe_zugeteilt` fällt auf 0, und Regel 4 dort ruft `linie_bedient(nein)`; dazu kommen `ladung_zurueck` für Posten auf Reede. Fracht legt weder die Reihenfolge fest noch, ob eine aufgelöste Linie die Menge der bedienten Linien verlässt. Dann rechnet der Wegplan zweimal, und AC-53 („genau einmal“) gilt nur mit `SR-Double`. Behebung: festlegen, dass `linie_bedient` für eine aufgelöste Linie nichts neu rechnet (oder die Reihenfolge der drei Aufrufe nennen), und ein Integrations-AC mit dem echten System Schiffe und Reisen ergänzen.
- [RECOMMENDED] Tuning Knobs: Die Spalte „Sicherer Bereich“ nennt die erlaubten Bereiche aus Formulas, nicht geprüfte. Bei `T_min_s` 600 ist `E_fracht` bis 1729, etwa 22 % des Anteils von 7800; bei 7200 liegt die Klemme bei 420 TEU je Tag, Hamburg und fünf weitere Häfen klemmen schon an Tag 0. Behebung: Bereiche enger fassen (etwa `T_min_s` 1800 bis 2160) oder die Spalte „Erlaubter Bereich“ nennen.
- [RECOMMENDED] Visual/Audio Requirements, Aufteilung: `umriss = rund_div(punkte · ohne_weg, wartend)` teilt bei einem leeren Hafen durch 0; `rund_div(x, 0)` erhöht nach Simulationskern AC-08 den Fehlerzähler E. Behebung: Umriss nur rechnen, wenn `punkte` > 0, sonst 0.
- [RECOMMENDED] Acceptance Criteria AC-28 (Ladung D) und AC-41: Die Fixtures setzen Ladung von Besitzer 2 an Häfen, von denen Besitzer 2 keinen Weg hat (Hafen 1 und Hafen 2). Nach Regel 7 wäre das Welt-Ladung; eine Implementierung, die Regel 7 beim Anlegen anwendet, besteht die ACs nicht. Behebung: festlegen, dass der Test-Seam `ladung_anlegen` Regel 7 nicht anwendet, oder Besitzer 2 eine Linie über diese Häfen geben.
- [NICE-TO-HAVE] AC-27: Nicht genannt ist, welche Linie aufgelöst wird. Ist es M, ändert das folgende `linie_bedient(M, nein)` nichts, und der Zähler wäre k + 2. Behebung: die Linie nennen, etwa die neu angelegte.
- [NICE-TO-HAVE] Player Fantasy (Empfehlung bei `standard`): weiterhin nicht vorhanden; ein kurzer Abschnitt aus Game Feel und Overview genügt.
Reviewed-Content-Hash: design/gdd/fracht-und-nachfrage.md 69b245d4a64a0b254b970180606a46be577b5698
Reviewed-Content-Hash: design/registry/entities.yaml 587cc0be62837ee63a76121ed3f85aff3dcfb279
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md a63d8fba9b7142eeb43791f061e2e1533c429b43
Reviewed-Content-Hash: design/gdd/simulationskern.md f38cd93b294edfef2a97bb58f8d52fd2561ac505
Reviewed-Content-Hash: design/gdd/schiffe-und-reisen.md 302e1961e48500eb4ec2728bc1d817345ec26543
Reviewed-Content-Hash: design/gdd/liniennetz-und-takt.md 2e92f3ff36998270ea450b3ef8da8192f1d8ee9b
Reviewed-Content-Hash: design/gdd/game-concept.md 98d0284e299bc6f2b405dd07c9215d154bf7f965
Reviewed-Content-Hash: design/gdd/systems-index.md ed2b8703afea2af41d3b9c63370e7ba2f3c1bf10

## Freigabe — 2026-11-12 — kein Review
Der Nutzer hat das Verdikt APPROVED angenommen. Statuszeile des GDD und Zeile 4 im Systemindex stehen auf Approved. Die sechs Empfehlungen und zwei Kleinigkeiten aus dem Re-Review sind offen und werden ohne neuen Lauf eingearbeitet. Die Stempel oben gelten für den Inhalt vor der Änderung der Statuszeile.

## Nachtrag nach dem Re-Review — 2026-11-12 — kein Review
Zwei Änderungen auf Wunsch des Nutzers, nach dem einzigen Re-Review und ohne neuen Lauf. Das Re-Review hat mit `T_min_s` 2160 geprüft.
- Formulas `abstand_s`, Tuning Knobs, Regeldaten `R0`: `T_min_s` von 2160 auf 1800. Ohne Klemme gehen jetzt bis 1680 TEU je Tag, der kürzeste Abstand ist 900 s. Der Satz, welche Häfen klemmen, nennt jetzt die Bedingung f > 1 680 000 / `aufkommen` statt einer Hafenliste (Empfehlung 1 des Re-Reviews).
- Formulas `fracht_ereignisse_tag`, AC-55, AC-56, Registry: höchstens 577 = 12 · 48 + 1 Ereignisse je Tag (7,4 % des Anteils von 7800), Tagesgrenze in AC-56 1154. Bei doppeltem Aufkommen bleibt es bei 257.
- AC-8: Zeile 1400 ohne den Vermerk „genau `T_min_s`“, neue Zeile 1680 → 1800, Zeile 2000 klemmt auf 1800.
- Neuer Abschnitt Player Fantasy nach dem Overview (Nice-to-have des Re-Reviews).
Status bleibt Approved. Offen sind weiter die Empfehlungen 2 bis 6 des Re-Reviews.

## Überarbeitung — 2026-11-12 — kein Review
Empfehlungen 2 bis 6 und die Kleinigkeit zu AC-27 aus dem Re-Review eingearbeitet, auf Wunsch des Nutzers und ohne neuen Lauf. Empfehlung 1 und Player Fantasy erledigte bereits der Nachtrag oben.
- Cross-References: Liniennetz und Takt mit `linie_angelegt` und `linie_aufgeloest`, Schiffe und Reisen mit Regeln 4 und 16 und `linie_bedient`; beide „vorhanden“.
- Regel 8, Regel 15, Edge Case „Linie aufgelöst“, Dependencies: Der Wegplan hängt an der Menge der aktiven, bedienten Linien und rechnet nur, wenn sich diese Menge ändert. Beim Auflösen einer bedienten Linie rechnet er genau einmal, gleich ob `linie_aufgeloest` oder `linie_bedient(nein)` zuerst kommt. Eine angelegte Linie ohne Schiff rechnet nicht mehr neu. Neue AC-74 (Logic, beide Reihenfolgen) und AC-75 (Integration mit dem echten System Schiffe und Reisen); AC-27 neu gefasst und nennt die Linien.
- Tuning Knobs: Spalte „Erlaubter Bereich“; geprüft sind nur die Startwerte. `T_min_s` nennt 1729 Ereignisse je Tag bei 600 und die Klemme bei 7200.
- Visual/Audio Requirements: Umriss nur bei `punkte` > 0.
- Test-Seam `ladung_anlegen` wendet Regel 7 nicht an (AC-28, AC-41).
- Korrektur zum Re-Review: Bei `T_min_s` 7200 klemmen an Tag 0 fünf Häfen (Hamburg, Rotterdam, New York, Singapur, Schanghai), nicht sechs.
Status bleibt Approved. Aus dem Re-Review ist nichts mehr offen.

## Überarbeitung — 2026-11-12 — kein Review
Hinweis aus dem Review von Schiffe und Reisen umgesetzt (Entscheidung des Nutzers: Wartezeit am Ladehafen behalten), ohne neuen Lauf.
- Regel 2: neues Feld `lade_hafen`. Regel 9: geladene Ladung behält `warten_seit` und setzt `lade_hafen`; ein fahrender Teil übernimmt `warten_seit` des Rests.
- Regel 11: `ladung_zurueck` am `lade_hafen` behält `warten_seit`, an jedem anderen Hafen gilt jetzt.
- Neuer Edge Case „Schiff gibt Ladung zurück, ohne abgefahren zu sein“; AC-28 ergänzt; neues AC-76.
Status bleibt Approved.
