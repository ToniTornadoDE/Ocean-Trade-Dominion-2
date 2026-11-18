# Review-Log: Entscheidungs-Oberfläche (GDD 17)

## Review — 2026-11-18 — Verdict: NEEDS REVISION
Review mode: lean · Workflow: standard
Scope signal: L
Specialists: keine (Lean-Modus)
Blocking items: 4 | Recommended: 10
Summary: Das GDD ist vollständig (6 von 6 Pflichtabschnitten; Formulas ist Pflicht wegen sieben dp-Formeln), die Formeln rechnen nach, und alle 14 vorgelagerten GDDs existieren, sind Approved und nennen 17. Blockierend sind zwei Widersprüche an der Schnittstelle zur Karte (Hafenwahl gegen den Brennpunkt-Vorrang; der Nachzug K2a ist in der Karte unvollständig) und zwei innere Widersprüche (Rückweg aus Hafenwahl und Verweisen gegen Regel 5; Regel 1 „alles unter `daumen_oben`“ gegen UI Requirements, Edge Cases und das Kontor). Der Vertrag mit 16 ist inhaltlich stimmig, im Wortlaut aber unvollständig (Empfehlung 1).
Prior verdict resolved: First review

Vollständigkeit: Overview, Detailed Design, Formulas, Edge Cases, Dependencies, Acceptance Criteria vorhanden. Player Fantasy und Tuning Knobs fehlen; bei `standard` ist das nur ein Hinweis, kein Blocker.

Abhängigkeiten: Simulationskern, Karte und Netzdarstellung, Brennpunkte und Maßnahmen, Prognose, Liniennetz und Takt, Schiffe und Reisen, Engpass und Grundsätze, Investitionen und Netzstile, Wirtschaft und Abrechnung, Spielstand, Fracht und Nachfrage, Ereignisse, KI-Reederei sowie Zeitraffer, Rückkehr, Logbuch existieren alle und nennen 17. Einstieg (19), Zweite Sprache (25) und Audio (26) haben noch kein GDD; das GDD sagt das selbst.

Registry: Alle 104 Eintragsnamen aus `design/registry/entities.yaml` wurden im ganzen Dokument gesucht (Unterstrich auch als Leerzeichen). 65 Zeilen haben getroffen; viele davon sind Fehltreffer wie „der Hafen“ für `r_hafen` oder „Stufe“. Kein Wert widerspricht der Registry. Nur die Beschreibung von `leiste_h` ist missverständlich (Empfehlung 4). Die Karte rechnet in `massstab_ue` `leiste_h` und `safe_u` getrennt, die Werte sind also stimmig.

Nachzüge aus c074bb3 geprüft: Schiffe und Reisen (Rümpfe ohne eigenes Tippziel, AC-54), Investitionen und Netzstile (UI-2, UI-3, UI-5), Karte (Zustand Hafenwahl, Interactions, Dependencies, `leiste_h`, OQ-3), Prognose (OQ-9), Spielstand (Ort des Menüs), Fracht und Nachfrage, KI-Reederei, Systemindex Zeile 17 sowie die Status-Spalten in Brennpunkte, Engpass, Liniennetz und Wirtschaft. Widersprüche stehen unten als Blocker 1 und 2 und als Empfehlungen 5 und 6.

Findings:

Blocker (nummeriert):

1. [BLOCKING] Detailed Design Regel 19 / Karte Regel 15: Hat ein Hafen einen Brennpunkt, meldet die Karte immer „Brennpunkt“, nie „Hafen“. Regel 19 lässt in der Hafenwahl aber jeden anderen Treffer als „Hafen“ ohne Wirkung. Ein Hafen mit Brennpunkt lässt sich deshalb weder wählen noch wieder herausnehmen. Bei „Direkte Linie planen“ (Regel 8) ist der erste Hafen genau so ein Hafen; auch sein erneutes Antippen zum Entfernen scheitert. Die Hafenwahl-Zeile der Karte sagt nur „Treffer Hafen wie bisher“. Die Lösung kann bei 17 liegen (in der Hafenwahl Treffer „Brennpunkt am Hafen“ als Hafen behandeln) oder bei der Karte (im Zustand Hafenwahl Häfen ohne Brennpunkt-Rang melden). Beide GDDs müssen dieselbe Regel tragen, AC-23 braucht einen Fall mit Brennpunkt-Hafen.
2. [BLOCKING] Detailed Design Regel 19 / Karte Darstellungstabelle / Investitionen (Nachzug K2a unvollständig): In der Karte tritt der Zustand Hafenwahl nur über „Linie anlegen“ ein. Die Variante „Region erschließen: Häfen der Region nur zeigen, keine Auswahl, Treffer ohne Wirkung“ fehlt dort. Dazu kommt ein inhaltlicher Widerspruch: Die Häfen einer Region, die noch nicht erschlossen ist, sind per Definition nicht erschlossen, und die Karte zeichnet nicht erschlossene Häfen in der Hafenwahl hohl. 17 will sie aber „frei“ zeigen. Zweiter Beleg für den unvollständigen Nachzug: `investitionen-und-netzstile.md` Zeile 390 nennt noch „Kai und Region auf der Karte“.
3. [BLOCKING] States and Transitions (Zeile Hafenwahl) gegen Regel 5: Die Zustandstabelle lässt „Abbrechen“ oder „‹ Zurück“ aus der Hafenwahl ins Investieren-Blatt oder ins Brennpunkt-Sheet führen. Nach Regel 5 führt „‹ Zurück“ immer zu Ebene 1. Dann landet der Spieler aus Kontor → Investieren → Linie anlegen im Kontor und aus Brennpunktliste → Brennpunkt-Sheet → „Direkte Linie planen“ in der Liste. Auch „Modus der Ebene 2“ (Tabelle in Regel 8) ist mehrdeutig: Ersetzt Linie anlegen die Ebene 2, oder ist es ein Zustand im selben Sheet? Gleiches gilt für die Verweise „Kai bauen“ und „Schiff kaufen“ aus einem Brennpunkt-Sheet auf Ebene 2. Die Regel für den Rückweg muss eindeutig sein, und AC-11 oder AC-23 müssen sie prüfen.
4. [BLOCKING] Detailed Design Regel 1 gegen UI Requirements, Edge Cases und das Kontor: Regel 1 verlangt, dass jedes Bedienelement unter `daumen_oben` liegt, und nennt als einzige Ausnahme das Hinweisband. UI Requirements erlaubt dort zusätzlich Griff und Kopfzeilen, der Edge Case zu Listen auch Listeneinträge. Das Kontor hat einen Kopf mit Kasse, Stichtag und Dispo-Band und dazu 7 Einträge (Abrechnung, Logbuch, Investieren, Grundsätze, Kredit, Tilgen, Spielstand). Bei mindestens 44 bis 48 dp je Eintrag passt es nicht in die 254 dp des Daumenbereichs auf der Referenz. Die Kernregel von Säule 2 wird damit auf der eigenen Oberfläche verletzt. `bedien_h` rechnet „das größte Sheet“, modelliert aber nur das Brennpunkt-Sheet. Linien-Panel (Takt-Stufen, Plus und Minus), Grundsätze-Blatt, Kontor und Bestätigungsstreifen sind nicht gerechnet. AC-8 prüft nur Maßnahmen-Felder und Primärknöpfe. Zu klären: welche Elemente über `daumen_oben` liegen dürfen (etwa scrollbare Listen und Einträge, die keine Maßnahmen sind) und welche nie, und ob das Kontor scrollt oder anders gegliedert wird.

Empfehlungen:

- [RECOMMENDED] Regel 18, Regel 2, AC-22, Dependencies, OQ-7 (Vertrag mit 16): 17 empfängt nur „Ende der Rückkehr“, die Folge ist für jeden Auslöser gleich. Daher kein Blocker. Trotzdem fehlen im Wortlaut zwei Wege: das Schließen eines hochgezogenen Logbuchs mit Merker `aus_rueckkehr` (16 Regel 14, AC-37) und die Meldung ohne Halbblatt direkt nach dem Einsetzen (16 Regel 13, AC-19). AC-22 und `FAKE_16` decken den Logbuch-Weg nicht ab. Regel 2 verdeckt die Leiste nur im „Lauf“; 16 Zeile 97 sagt „Lauf und Rückkehr“. Offen ist auch, ob die Leiste bei offenem Logbuch von 16 (aus der Rückkehr oder über Kontor → Logbuch) sichtbar ist. Außerdem führt 17 System 16 noch als „Designed, vorläufig bis dessen Freigabe“ (Interactions, Dependencies, Cross-References), OQ-7 ist offen. 16 ist seit 68a06be Approved und verlangt in seiner Zeile 391, OQ-7 mit der Freigabe zu schließen.
- [RECOMMENDED] Regel 5, States and Transitions (Folge), Edge Cases (Folge): Ein Tipp auf die Leiste bei offenem Sheet kann nicht vorkommen, weil die Leiste dann verdeckt ist (Regel 2, AC-11). Die Stellen „Tipp auf die Leiste ersetzt den Stapel“, „Folge → Austritt: Leiste“ und „in der Folge … die Leiste nutzt“ greifen deshalb nie. Streichen oder umformulieren.
- [RECOMMENDED] Regel 21 und Regel 5: Ein Tipp auf das Hinweisband bei offenem Stapel ist nicht geregelt. Das Band bleibt laut Edge Case sichtbar. Ersetzt das Menü Spielstand dann den Stapel?
- [RECOMMENDED] Regel 1 und Registry `leiste_h`: „`leiste_h` (72 dp plus Safe Area unten)“ und die Registry-Beschreibung „Höhe der Leiste … plus Safe Area“ lesen sich, als enthalte `leiste_h` die Safe Area. Laut Formel `leiste_gesamt` und Karte `massstab_ue` ist sie ohne. Wortlaut angleichen.
- [RECOMMENDED] Schiffe und Reisen Zeile 393 (Nachzug K1): Der Absatz „Tippziel“ sagt nur, ein Rumpf treffe seine Linie. Laut Karte Regel 15 trifft ein Rumpf ohne Linie (Überführung, Reede) den nächsten Hafen. Den Fall ergänzen und klären, ob überführende Schiffe in einer Schiffsliste eines Hafen-Panels stehen. Sonst ist ihr Schiffs-Panel nicht erreichbar.
- [RECOMMENDED] Wirtschaft und Abrechnung AC-48: Dort heißt es, der Bogen sei ohne Stichtag „über die Kasse erreichbar“. In 17 führt der Weg über Kontor → Abrechnung. Wortlaut angleichen.
- [RECOMMENDED] Tuning Knobs (advisory bei `standard`): `leiste_h` gehört jetzt 17, und die Karte verweist auf 17. Die Stellgrößen `rand_ui`, `luecke`, `daumen_anteil`, `zeile_h`, `knopf_h`, `rand_unten`, `karte_rest`, `sheet_min`, `einsatz_h`, `zieh_zu_max`, `zieh_zu_anteil` und `sichern_verzug_ms` stehen nur verstreut in Formulas und Game Feel. Eine Tabelle mit sicheren Bereichen und Wirkung wäre hilfreich.
- [RECOMMENDED] Formulas `zieh_zu`: Die Output Range nennt 48 bis 160 dp. Bei `zieh_zu_anteil` 0,2 und `sheet_min` 160 sinkt die Untergrenze auf 32 dp.
- [RECOMMENDED] Regel 19 und Formel `sheet_oben`: Ob der Spieler die Karte während der Hafenwahl ziehen und zoomen darf, ist nicht geregelt. Häfen unter dem Sheet sind sonst nicht wählbar, weil Tipps auf einem Sheet nicht bewertet werden.
- [RECOMMENDED] Regel 3: „N ist gleich `massnahmen_je_brennpunkt` 3“. Die Registry erlaubt für `massnahmen_je_brennpunkt` die Spanne 2 bis 3. Festlegen, ob N mitgeht oder fest 3 bleibt.

Nicht geändert: das GDD selbst, der Systemindex und die anderen GDDs. Blocker behebt die Autoren-Session.

Reviewed-Content-Hash: design/gdd/entscheidungs-oberflaeche.md 214cbf7c7e5ee87ce4a2642eed3b16f29f606f31
Reviewed-Content-Hash: design/registry/entities.yaml 416cf2edbceb5fad6c2e7bbd921fa9b68f511d94
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/game-concept.md 0abbf5c38bcd7dadff88697f320ff1fa41dc8e63
Reviewed-Content-Hash: design/gdd/karte-und-netzdarstellung.md b50994a82398203db10423c2f0a2ba591893e820
Reviewed-Content-Hash: design/gdd/schiffe-und-reisen.md 6e9c86b3f96da182c11ab0dcca0934a319e0c344
Reviewed-Content-Hash: design/gdd/investitionen-und-netzstile.md 79c8fc7c3a975a4d49c69dbcf4d634edddf92d55
Reviewed-Content-Hash: design/gdd/zeitraffer-rueckkehr-logbuch.md aae90919cafc15312aa2c21a61e5aa8d889a5701
Reviewed-Content-Hash: design/gdd/wirtschaft-und-abrechnung.md 7bda82c5d68248ab3075f008ab592f5b5c768104
Reviewed-Content-Hash: design/gdd/prognose.md 7ca391ea2e22ecd2e5cb25bb0169a3c8be91818e
Reviewed-Content-Hash: design/gdd/spielstand.md 6fc8edc2ca38f6f1264efe3fb2d22901bf83a69e
Reviewed-Content-Hash: design/gdd/brennpunkte-und-massnahmen.md 29025186e55139a909f2e51066d79a854feca28d
Reviewed-Content-Hash: design/gdd/engpass-und-grundsaetze.md ac063b9a0e945b2071d0a7a2423f9d49ff49cf74
Reviewed-Content-Hash: design/gdd/liniennetz-und-takt.md dcb2066c9cac60c7883da1b5d912a7f3106055b5
Reviewed-Content-Hash: design/gdd/simulationskern.md c387a3bf1954ceb4eafdcbb27bb72fd0c4af33fb
Reviewed-Content-Hash: design/gdd/fracht-und-nachfrage.md 3158e627cc37ba5b4b4fb788043ed29d589b346f
Reviewed-Content-Hash: design/gdd/ki-reederei.md bc8bc07d8fdf2dc338fc602bc8b3c0585613dd7a
Reviewed-Content-Hash: design/gdd/ereignisse.md 0704d22e242cce18065447e6f01861de4d6f7c30
Reviewed-Content-Hash: design/gdd/systems-index.md 8b7f59d550a8899d566bb1716082e47f5a5abcd7

Blocker behoben — 2026-11-18 (Autoren-Session, ohne neues Review):
1. Regel 19 und Edge Cases: In der Hafenwahl wertet 17 einen Treffer „Brennpunkt an einem Hafen“ als Treffer dieses Hafens; Brennpunkt an Linie, Linien und „leer“ ändern nichts und schließen nichts (Regel 6 angepasst). Karte (Darstellungstabelle, Zeile Hafenwahl) trägt dieselbe Regel; AC-23 hat den Fall „Direkte Linie planen“ mit Brennpunkt-Hafen.
2. Regel 19: zweite Form „nur zeigen“ für Region erschließen; die Häfen der Region sind freigestellt, bleiben aber hohl (nicht erschlossen), ohne Ziffern, kein Treffer wirkt. Nachzug in Karte (Zeile Hafenwahl) und Investitionen (UI-Requirements-Zeile) mit Datum; AC-23 prüft die Form.
3. Regel 5: „‹ Zurück“ führt zur Herkunft; öffnet Ebene 2 eine weitere Oberfläche, rückt der Stapel nach (weiter höchstens 2 Ebenen). Linie anlegen ist ein Zustand des Investieren-Blatts, kein Sheet; „Abbrechen“ → Liste des Blatts, „‹ Zurück“ → Herkunft, „‹ Häfen“ im Schritt Takt. Regel 8, Zustandstabelle, UI-Flüsse, AC-11 angepasst.
4. Regel 1: alle Felder, Primärknöpfe, Streifen-Knöpfe, Verweise und Listeneinträge unter `daumen_oben`; Listen scrollen in einem Listenbereich ab `daumen_oben` (Kontor: 7 Einträge, sichtbar 4,9). Darüber nur Lesezeilen und vier benannte Ansichts-Elemente (Hinweisband, Griff, „‹ Zurück“, Reiter des Grundsätze-Blatts). `bedien_h` gilt für jede Oberfläche (Erläuterung in Formulas); Edge Case Listen, UI Requirements, AC-8 angepasst. Säule 2 bleibt unverändert: jede Entscheidung liegt im Daumenbereich.
Mockup: `.playwright-mcp/eo-blocker.png`. Empfehlungen nicht bearbeitet.
