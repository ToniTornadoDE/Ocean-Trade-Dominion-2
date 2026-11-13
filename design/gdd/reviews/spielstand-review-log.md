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
