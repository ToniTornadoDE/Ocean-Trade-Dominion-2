## Review — 2026-11-13 — Verdict: NEEDS REVISION
Review mode: lean · Workflow: standard
Scope signal: L
Specialists: none (lean)
Blocking items: 5 | Recommended: 11
Summary: Alle 6 bei `standard` geforderten Abschnitte sind vorhanden. Format, Datenprüfsumme, Sicherungstakt und Meldungsweg sind sauber und gut testbar, und die Registry zeigt keinen Konflikt (51 Namen gesucht, 4 Begriffe mit 23 Treffern). Die Blocker liegen an den Rändern: Mehrere Tabs schreiben Plätze ohne Generationsprüfung. Das GDD nimmt für IndexedDB ein anderes Verhalten an, als die W3C-Spezifikation vorschreibt (§2.7.2 reiht Transaktionen ein). Beim Import ist unklar, was mit den Journal-Einträgen geschieht. Dazu kommen ein Zählfehler in AC-03 und der Freigabe-Vorbehalt im Simulationskern. Das Verdikt stammt allein aus der Hauptprüfung, in `lean` läuft kein creative-director.
Prior verdict resolved: First review
Findings:
- [BLOCKING] Core Rules 3, 8, 10: Das Platzschreiben prüft die Generation nicht in seiner Transaktion, und für gleiche Sicherungsnummern fehlt ein Tie-Break. Ein veralteter Tab kann so einen Platz überschreiben, nachdem der neue Tab seine Journal-Einträge nach Regel 9 gelöscht hat. Dann fehlen dessen Eingriffe.
- [BLOCKING] Core Rule 10, States and Transitions (Zeile 91), Game Feel, AC-21: Nach W3C IndexedDB 3.0 §2.7.2 startet eine Lese-Schreib-Transaktion erst, wenn alle früheren mit überlappendem Umfang beendet sind. Der neue Versuch wartet also hinter der hängenden Transaktion. Teilen Platz und Journal einen Store, wartet auch ein Eingriff auf das Platzschreiben. Die Aufteilung auf Stores muss festgelegt werden, und der Fake-Speicher in AC-21 muss die Einreihung nachbilden. Das Zurückrollen bei Abbruch ist in §2.7.1 belegt; NOT SOURCEABLE gilt nur noch für die Frage, ob WebKit sich daran hält.
- [BLOCKING] Core Rules 15 bis 17, AC-27, AC-31: Es ist offen, ob die Journal-Einträge aus dem Exportblock beim Ersetzen eingerechnet oder neu gestempelt ins Journal geschrieben werden. Sonst gehen beim Umzug vom Tab in die App die letzten Eingriffe verloren. Für den Export fehlt der Filter aus Kern-Regel 26: Einträge nur ab einer Generation von `journal_basis`, Ende beim ersten beschädigten Eintrag.
- [BLOCKING] Acceptance Criteria AC-03: AC-03 verlangt zehn int64-Felder plus die Abschnittsanzahl. Regel 4 ergibt zusammen nur zehn Felder.
- [BLOCKING] Open Questions (Zeile 448): Der Simulationskern verlangt in Open Questions (Zeile 660), Größe und Schreibdauer eines vollen Platzes vor der Freigabe dieses GDD zu messen. Der Nutzer muss entscheiden: messen oder den Vorbehalt ausdrücklich verschieben.
- [RECOMMENDED] Formulas, `journal_ungesichert`: Der Wertebereich ist auf `journal_platz_max + k_schreiben` gedeckelt. Die Edge Cases sagen dagegen, dass das Journal ohne Grenze wächst.
- [RECOMMENDED] Formulas, `platz_faellig`: Die Variable `schreibt` sollte wie Regel 8 nur Schreibvorgänge innerhalb von `platz_frist_ms` zählen.
- [RECOMMENDED] Acceptance Criteria: In AC-17 ist bei genau 10 · 30 s offen, ob es 10 oder 11 Schreibvorgänge sind. AC-43 hat keine Toleranz. In AC-40 fehlen „Exportiert, weiter in der App“, „Migration gescheitert“ und „Beide Spielstandplätze ungültig“.
- [RECOMMENDED] Kopfzeile: Das GDD sagt „In Design“, der Systemindex sagte „Designed“.
- [RECOMMENDED] Registry: `journal_platz_max` und `platz_frist_ms` fehlen.
- [RECOMMENDED] Edge Cases, neue Welt: Gelingt der erste Platz und scheitert der zweite, lädt beim nächsten Start trotzdem die neue Welt, obwohl „Speichern nicht möglich“ gemeldet wurde.
- [RECOMMENDED] Core Rule 11: Ein Tab mit älterem Build kann die Generation beanspruchen, mit „Bitte aktualisieren“ scheitern und so den laufenden Tab sperren.
- [RECOMMENDED] Core Rule 12: Es fehlt ein Migrationsweg, um ein System zu entfernen. Die globale Schema-Version ist nicht definiert.
- [RECOMMENDED] Core Rule 6: Offen ist, wie Zwischenstände, also volle Zustandskopien, in `verwaltung` kodiert werden und wo der Seed liegt.
- [RECOMMENDED] Dependencies: Vier GDDs nennen Spielstand nicht in ihren Dependencies (steht schon in Open Questions).
- [RECOMMENDED] Game Feel: Prüfsumme und Kodieren laufen auch beim Laden im Hauptthread. Das sollte zusammen mit `c_max_us` und AC-42 gemessen werden.
Reviewed-Content-Hash: design/gdd/spielstand.md 463e353daf7ee520a06995d5e214cf01b316c70e
Reviewed-Content-Hash: design/registry/entities.yaml cd36a2a8d140ad1fd86b2adac776f946b092b237
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md a63d8fba9b7142eeb43791f061e2e1533c429b43
Reviewed-Content-Hash: design/gdd/simulationskern.md fa3c319192316a7692eda89af64f5a4e8b10f691
Reviewed-Content-Hash: design/gdd/game-concept.md 98d0284e299bc6f2b405dd07c9215d154bf7f965
Reviewed-Content-Hash: design/gdd/weltdaten.md 701795a486bd8814b83d4d20f8528d047e537b38
Reviewed-Content-Hash: design/gdd/liniennetz-und-takt.md 147ef4179997dca04be2453ca1d74d744b72c19e
Reviewed-Content-Hash: design/gdd/fracht-und-nachfrage.md d97c883cca136ca718b3a1bd897a9f40668eb619
Reviewed-Content-Hash: design/gdd/schiffe-und-reisen.md 90a47a71bb222757ff65ae3306e4746ca1950205
Reviewed-Content-Hash: design/gdd/engpass-und-grundsaetze.md e9fd0a8fbe6761dafb95b2bc4b54e8c3baff357b
Reviewed-Content-Hash: design/gdd/wirtschaft-und-abrechnung.md 7fc58feaaf3652e725b32c2ca692a07c93f2a394

## Review — 2026-11-13 — Verdict: NEEDS REVISION
Review mode: lean · Workflow: standard
Scope signal: L
Specialists: none (lean)
Blocking items: 1 | Recommended: 14
Summary: Re-Review nach Commit `4814e26`. Alle fünf Blocker des ersten Reviews sind behoben: Wächterkopie und Tie-Break (Regeln 3 und 11, AC-44, AC-45), drei Stores mit Einreihung nach W3C §2.7.2 (Regel 2, AC-21), Export-Filter und neu gestempeltes Journal beim Import (Regeln 15 und 17, AC-27, AC-31), AC-03 mit 84 Byte Kopf und der vom Nutzer verschobene Messvorbehalt, gleichlautend im Simulationskern. Die Registry zeigt keinen Konflikt (51 Namen gesucht, 18 Treffer). Es bleibt ein neuer Blocker aus derselben Fehlerklasse wie Blocker 1: Der Store `klein` hat keinen Wächter. Nach der Regel des Nutzers (höchstens ein Re-Review je GDD) wird er direkt behoben, ohne weiteren Review-Lauf. Das Verdikt stammt allein aus der Hauptprüfung, in `lean` läuft kein creative-director.
Prior verdict resolved: Yes (alle 5 Blocker behoben; von den 11 Empfehlungen sind 2 erledigt, Kopfzeile und `schreibt`, 9 offen)
Findings:
- [BLOCKING] Core Rule 3: Nur `plaetze` und `journal` prüfen den Wächter. Ein veralteter Tab kann deshalb weiter `zuletzt_aktiv` und die Zielzeit eines endenden Fensters in `klein` schreiben. So verschiebt er, ob die nächste Rückkehr des neuen Tabs als Öffnen gilt und wann das Fenster endet, und das ändert den Nachweis. Das widerspricht dem Simulationskern, Edge Case „zweiter Tab“ („schreibt er nicht mehr“). Behebung: Jede Transaktion auf `klein` liest zuerst den Generationseintrag im selben Store und bricht ab, wenn er höher ist. AC-44 wird entsprechend ergänzt.
- [RECOMMENDED] Edge Cases (Zeile 227): Das Beanspruchen der Generation hat keine Frist. Hängt die Platztransaktion im alten Tab, bleibt der neue Tab ohne Meldung auf dem Ladebildschirm, und kein AC prüft das.
- [RECOMMENDED] States and Transitions (Zeile 91), Game Feel: Die Aussage „Journal-Einträge warten nie“ stimmt nicht, solange ein anderer Tab beansprucht, weil das Beanspruchen auch `journal` umfasst.
- [RECOMMENDED] Core Rule 17: Ersetzt der Import das Journal, muss die Wächterkopie erhalten bleiben; ein Leeren des ganzen Stores würde sie löschen.
- [RECOMMENDED] Core Rule 15: Scheitert die Prüfung der Regeldaten vor dem Lesen der Plätze, liegt kein Stand im Speicher des Tabs. Der Export muss dann nur lesend auf die Datenbank zugreifen.
- [RECOMMENDED] Core Rule 14: Das „Log des laufenden Besuchs“ für Brennpunkte und Maßnahmen ist nicht als Nutzer von `log_beginn` genannt. Heute deckt es der Zwischenstand aus Kern-Regel 17 ab.
- [RECOMMENDED] Formulas, `journal_ungesichert`: Der Wertebereich widerspricht dem unbegrenzten Wachstum in den Edge Cases (aus dem ersten Review, offen).
- [RECOMMENDED] Acceptance Criteria: AC-17 lässt an der Grenze 10 oder 11 Schreibvorgänge offen. AC-43 hat keine Toleranz. In AC-40 fehlen „Exportiert, weiter in der App“, „Migration gescheitert“ und „Beide Spielstandplätze ungültig“ (offen).
- [RECOMMENDED] Registry: `journal_platz_max` und `platz_frist_ms` fehlen (offen).
- [RECOMMENDED] Edge Cases, neue Welt: Der Fall, dass der erste Platz gelingt und der zweite scheitert, fehlt (offen).
- [RECOMMENDED] Core Rule 11: Ein Tab mit älterem Build kann die Generation beanspruchen und den laufenden Tab sperren (offen).
- [RECOMMENDED] Core Rule 12: Es fehlt ein Migrationsweg, um ein System zu entfernen, und die globale Schema-Version ist nicht definiert (offen).
- [RECOMMENDED] Core Rule 6: Offen ist, wie Zwischenstände und der Seed in `verwaltung` kodiert werden.
- [RECOMMENDED] Dependencies: Fracht und Nachfrage, Schiffe und Reisen, Engpass und Grundsätze sowie Weltdaten nennen Spielstand weiterhin nicht (offen).
- [RECOMMENDED] Game Feel: Prüfsumme und Kodieren laufen beim Laden im Hauptthread und sollten mit AC-42 gemessen werden (offen).
Reviewed-Content-Hash: design/gdd/spielstand.md fe7e7d39580c93fd65ff923fea5ba2baeedda0b9
Reviewed-Content-Hash: design/registry/entities.yaml cd36a2a8d140ad1fd86b2adac776f946b092b237
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md a63d8fba9b7142eeb43791f061e2e1533c429b43
Reviewed-Content-Hash: design/gdd/simulationskern.md 66f8e04c29a604619f899e1e24ac798214f7fa65
Reviewed-Content-Hash: design/gdd/game-concept.md 98d0284e299bc6f2b405dd07c9215d154bf7f965
Reviewed-Content-Hash: design/gdd/weltdaten.md 1bd710d7553ad6da4352e6e314714e51fca7699a
Reviewed-Content-Hash: design/gdd/liniennetz-und-takt.md 0e1ad530c272b8d4fc18577beb28c21b9168fec6
Reviewed-Content-Hash: design/gdd/fracht-und-nachfrage.md 9634454e2f0f59852cff197fe5a6d714294072c5
Reviewed-Content-Hash: design/gdd/schiffe-und-reisen.md c05a4abba10d5ae75954fc01090be21f3d86eb15
Reviewed-Content-Hash: design/gdd/engpass-und-grundsaetze.md e8ab66de38627fe6f2e2e3d5cc0665710f5490fb
Reviewed-Content-Hash: design/gdd/wirtschaft-und-abrechnung.md 7fc58feaaf3652e725b32c2ca692a07c93f2a394
Reviewed-Content-Hash: design/gdd/brennpunkte-und-massnahmen.md a773e5e2b80a7a955618b63de30768e0d35efec3
