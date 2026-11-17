# Review-Log: Test-Messung

## Review — 2026-11-16 — Verdict: NEEDS REVISION
Review mode: lean · Workflow: standard
Scope signal: M
Specialists: none (lean)
Blocking items: 4 | Recommended: 11
Summary: Erstes Review in eigener Session. Pflichtabschnitte vollständig (6/6, Player Fantasy und Tuning Knobs bei `standard` nur advisory); Beispiele und AC-Rechnungen zu `testtag`, `rueckkehr_tage`, `trefferquote_pm` und `messung_groesse` (binär) nachgerechnet und korrekt, Registry ohne Konflikt. Vier Blocker: Die Textgröße von `LWME` überschreitet die Grenze aus AC-13, beim Weltstart entsteht kein Besuchssatz, „Voll“ widerspricht dem Weltwechsel, und der Ort der Datenwerte kann Regel 1 brechen. Die bewusst offenen Nachzüge (Spielstand Regel 1 und Menü, Kern-Dependencies) zählen nicht als Befund.
Prior verdict resolved: First review
Findings:
- [BLOCKING] Formulas `messung_groesse`, AC-13: `LWME` als kompaktes JSON mit vollen Listen (512/512, 16 Builds à 32 Byte, 16 Weltwechsel) ergibt 33 980 Byte bei Status 0 und 38 076 Byte bei Status 2 mit `null`, AC-13 erlaubt 28 672; typische Werte ergeben 25 276. Textgröße als Formel definieren und AC-13 mit festen Feldwerten fassen.
- [BLOCKING] Regel 3, AC-21: Regel 3 nimmt ein Öffnen des Kerns auch beim ersten Start an. Kern Regel 17 definiert Öffnen nur als Rückkehr nach `besuch_pause_s`, und Spielstand (Edge Cases, neue Welt) geht direkt nach Live. Ohne Quelle fehlen der erste Besuchssatz, `start_utc_s` und Testtag 1, ebenso der erste Satz nach einem Weltwechsel. AC-21 nennt keine Pause vor dem Laden.
- [BLOCKING] States and Transitions gegen Edge Cases: Laut Tabelle bleibt „Voll“ bis zu einer neuen Welt. Laut Edge Case laufen Start und Listen über den Weltwechsel weiter.
- [BLOCKING] Regel 2, Formeln: Für `messung_aktiv`, `besuche_max`, `eingriffe_max`, `builds_max`, `weltwechsel_max` und `test_tage` fehlt der Ort (Klasse A oder B, Kern Tuning Knobs). Liegen sie in den Regeldaten, bringt ein Umschalten eine neue Regeldaten-Version. Offene Nachweise werden dann „nicht ermittelt“ (Nachweis Regel 12), entgegen Regel 1.
- [RECOMMENDED] Edge Cases, Uhr: Nach `tag_lokal` sind die Richtungen vertauscht. Nach Osten kann ein Tag übersprungen erscheinen, nach Westen können zwei Besuche auf denselben Testtag fallen.
- [RECOMMENDED] Regeln 6 und 10, Edge Case Übernahme beim Laden: Ein Eingriff, der bei voller Liste verworfen wurde, fehlt in der Doppel-Prüfung. Jedes Neuladen erhöht `eingriffe_verworfen` erneut.
- [RECOMMENDED] Edge Case `messung_aktiv` true/false/true: „nichts wird nachgetragen“ widerspricht dem zweiten Satz, laut dem die Laderegel gehaltene Fenster doch übernimmt. Klarstellen, dass nur Besuchssätze fehlen.
- [RECOMMENDED] Regel 7: Vorrang fehlt für eine Investition über `eingriffe_nachweis_max` (Status 1 oder 2).
- [RECOMMENDED] Regel 9: Überzählige Builds teilen den Index mit dem letzten echten Build und verfälschen die Auswertung je Runde (AC-16). Einen eigenen Index „verworfen“ vorsehen. Die Längengrenze der Kennung (implizit 32 Byte) fehlt.
- [RECOMMENDED] UI Requirements, Format `LWME`: Keine Personenkennung. AC-17 (zwei Texte derselben Person) und Kriterium 4 („3 von 5“) brauchen eine Zuordnung, sonst nur über das Testprotokoll.
- [RECOMMENDED] Regel 10: „Erste behalten“ ohne Zurücksetzen verliert über mehrere Runden die späteren Runden, und die braucht Kriterium 2 („nach 2 Korrekturrunden“). Das folgt aus der Nutzerentscheidung; nur die Folge prüfen, etwa mit Runden-Reset oder Testprotokoll.
- [RECOMMENDED] Regel 3: Lesezeitpunkt von `hub_pm` und `regionen` festlegen (vor oder nach dem Nachholen). Regel 4 nennt die Formel `rueckkehr_tag`, die Formel heißt `lokaler_tag und testtag`.
- [RECOMMENDED] Edge Cases: Ein Absturz im Nachholen vor dem ersten Sicherungspunkt (`nachhol_sicherung_s`) verliert den Besuchssatz. Ein Neuladen innerhalb von `besuch_pause_s` erzeugt keinen neuen Satz.
- [RECOMMENDED] AC-23 und AC-25: Bei AC-23 ist „Schlüssel, der einen Messwert anzeigt“ nicht eindeutig prüfbar. Bei AC-25 fehlt das Messverfahren (Warmlauf, Median, Maximum, Zahl der Läufe wie im Kern).
- [RECOMMENDED] Tuning Knobs (advisory bei `standard`), Registry: Abschnitt anlegen, der auch Blocker 4 löst. Registry `rueckkehr_tage` `output_range` [0, 13] gilt nur für N = 14, `test_tage` reicht von 2 bis 60.
Reviewed-Content-Hash: design/gdd/test-messung.md f31580af233cf5ee196250283db160b03c14c5a0
Reviewed-Content-Hash: design/registry/entities.yaml 47567ff0f17ef43b4b32c80def974073ebe14620
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/nachweis.md 2194659da1a57fbb7f0c35438695d8f78e0dd960
Reviewed-Content-Hash: design/gdd/prognose.md d22975ad03f5b2b59ebbc6cd3a670b0fa6035331
Reviewed-Content-Hash: design/gdd/spielstand.md cff2d3165730af3459b17339b7f29e92b0260dff
Reviewed-Content-Hash: design/gdd/simulationskern.md 0fa579857206e02534af05d23a706f0ffbb8fb1f
Reviewed-Content-Hash: design/gdd/investitionen-und-netzstile.md 494230a4c6a1ae774c3a37667a753abf1aa5e2e1
Reviewed-Content-Hash: design/gdd/game-concept.md 0abbf5c38bcd7dadff88697f320ff1fa41dc8e63

## Review — 2026-11-17 — Verdict: NEEDS REVISION
Review mode: lean · Workflow: standard
Scope signal: M
Specialists: none (lean)
Blocking items: 1 | Recommended: 8
Summary: Re-Review nach Commit 930b10a. B2 bis B4 und alle 11 Empfehlungen sind behoben. B1 ist nur teilweise behoben: Die Formel `lwme_groesse` ist neu, ihre Listenbreiten sind nachgerechnet und stimmen. Die Konstante 368 setzt aber 99 Byte für sechs ungenannte Kommando-Namen voraus (Gerüst ohne `arten` 269 Byte), während die GDDs mindestens 8 bis 10 Spieler-Kommandos kennen. Die „genau“-Werte in AC-13b lassen sich deshalb nicht nachbauen. Registry ohne Konflikt (52 Treffer). Nach der Regel „höchstens ein Re-Review“ wird der Blocker direkt behoben, ohne weiteren Lauf.
Prior verdict resolved: Partial (B2, B3, B4 Yes; B1 No)
Findings:
- [BLOCKING] Formulas `lwme_groesse`, AC-13b: `arten` (Namen und Anzahl) festlegen, danach Gerüst, Index-Breite von `art` und 37 612 neu rechnen. Für den typischen Fall „genau 5 381“ fehlen alle Feldwerte: feste Werte nennen oder auf „höchstens“ umstellen.
- [RECOMMENDED] Regel 3: Der Satz zu Weltstart oder Import wird erst nach dem Schreiben beider Plätze angehängt, gesichert erst nach `platz_takt_s` (120 s). Die Aussage „ein kurzer Besuch steht im nächsten Platz“ gilt dort nicht, und ohne den ersten Satz fehlt `start_utc_s`.
- [RECOMMENDED] Formulas `messung_groesse`: „`kopf_byte` höchstens 760“ gilt nur für die Startwerte, bei 64/64 sind es etwa 2,9 KB.
- [RECOMMENDED] Formulas `lwme_groesse`: An den oberen Spannen brauchen die Positionen 4 Stellen, die 149 356 Byte sind zu niedrig.
- [RECOMMENDED] AC-26: „30 s“ ist gleich `nachhol_sicherung_s` (30), ein Wettlauf. „nach bestätigtem Sicherungspunkt“ oder mehr als 30 s verwenden.
- [RECOMMENDED] Edge Cases Tab und App, AC-17: Gleiche `person` gibt es nur nach einem Import. Bei zwei getrennten Starts greift die Vereinigung nie.
- [RECOMMENDED] States and Transitions: Die Übergänge Läuft → Aus und Voll → Aus fehlen.
- [RECOMMENDED] Interactions: Die Zeile Spielstand nennt die Ereignisse „neue Welt bereit“ und „Import geladen“ nicht. Das Beispiel `messung_groesse` (2 800 Byte) zählt den Kopf nicht mit.
Reviewed-Content-Hash: design/gdd/test-messung.md 14c93fcd9f0b12da7d99788aedb1557bd928f381
Reviewed-Content-Hash: design/registry/entities.yaml e297aba5135628fa7850923c5ced3672cce52b30
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/nachweis.md 2194659da1a57fbb7f0c35438695d8f78e0dd960
Reviewed-Content-Hash: design/gdd/prognose.md d22975ad03f5b2b59ebbc6cd3a670b0fa6035331
Reviewed-Content-Hash: design/gdd/spielstand.md 9379823b77771da5d795d4a41a75dea35721ae0d
Reviewed-Content-Hash: design/gdd/simulationskern.md 0fa579857206e02534af05d23a706f0ffbb8fb1f
Reviewed-Content-Hash: design/gdd/investitionen-und-netzstile.md 494230a4c6a1ae774c3a37667a753abf1aa5e2e1
Reviewed-Content-Hash: design/gdd/game-concept.md 0abbf5c38bcd7dadff88697f320ff1fa41dc8e63
