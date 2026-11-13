## Review — 2026-11-08 — Verdict: NEEDS REVISION
Review mode: lean · Workflow: full
Scope signal: XL
Specialists: none (lean)
Blocking items: 7 | Recommended: 12
Summary: Alle 8 Abschnitte sind vorhanden, alle 16 Formeln und ihre Beispiele stimmen beim Nachrechnen, und die Registry enthält keinen Konflikt (8 Begriffe, 40 Zeilen). Die Lücken liegen an den Grenzen des Kerns: stabile Identität im Kontrollverlauf, Sicherung der Kommandos, Definition von „Öffnen“, Prüfung der Uhr, Tag-Schema und Rechenbudget neben Live. Sie sind lokal behebbar, untergraben ohne Behebung aber genau die versprochene Verlässlichkeit. Das Verdikt stammt allein aus der Hauptprüfung, in `lean` läuft kein creative-director.
Prior verdict resolved: First review
Findings:
- [BLOCKING] Core Rules 9, 13, 17: Die Vergabe stabiler Entitäts-IDs fehlt; ein weggelassener Eingriff kann spätere IDs verschieben und unbeteiligte Ziehungen ändern. Es fehlt auch die Zusage, dass KI-Kommandos im Hauptverlauf vor Spielerkommandos derselben Sekunde liegen; AC-13 und AC-36 decken beides nicht ab.
- [BLOCKING] Core Rules 11, 26: „Sofort gesichert“ passt nicht zu den zwei Spielstandplätzen. AC-44 setzt ein eigenes Journal voraus, das nirgends definiert ist; beim gescheiterten Schreiben (Zeilen 396, 402) ist ein Kommando angenommen, aber nicht gesichert, gegen Zeile 394.
- [BLOCKING] Core Rule 17: „Öffnen“ trifft die Handy-Fälle nicht. Ein Reload nach 30 s beendet das Fenster, Einfrieren ohne Signal (Live → Nachholen) gilt nicht als Öffnen, ein Blick ohne Eingriff beendet das Fenster nach Minuten.
- [BLOCKING] Edge Cases, Uhr (Zeile 386): Die Plausibilitätsprüfung läuft nur beim Laden. Pausiert → Nachholen und Live → Nachholen fragen nicht, ein falsches Datum wird dauerhaft.
- [BLOCKING] Core Rule 15, Cross-References (Zeile 530): Das Tag-Schema aus dem TD-PHASE-GATE-Vertrag fehlt: Format, Vergabe, Weitergabe an Folgeereignisse, Mischregel, Obergrenze je Buchung, Zugehörigkeit zur Prüfsumme.
- [BLOCKING] Core Rule 25, Formel prognose_rechenzeit (Zeile 360), AC-52: Keine Regel für das Budget zwischen Live, Prognose und Kontrollverlauf. Die Prognose rechnet CPU-Zeit statt Wanduhr; in 100 ms Anzeigezeit passen rund 3629 s Horizont statt 7776 s.
- [BLOCKING] Core Rule 19, Edge Cases (Zeile 420), UI Requirements, AC-54: Kausal-Tags sind eine Näherung, das GDD verbietet aber jede Schätzung im Nachweis. Für die Bauart fehlt eine Schwelle; die zulässige Abweichung ist eine Designentscheidung vor dem Spike.
- [RECOMMENDED] Tuning Knobs (Zeile 484): `ereignisse_je_sekunde_max` 10 000 verletzt die eigene Grenze; mit Zeitscheiben liegt sie bei rund 7493. Regel 21 nennt Scheiben nur für das Nachholen.
- [RECOMMENDED] Formel kontroll_rechenzeit: Keine Zielzeit bis zum Nachweis; bei 3 Eingriffen rund 15,5 s Wanduhr nach 48 Stunden, rund 108 s nach 14 Tagen.
- [RECOMMENDED] Core Rule 11, Edge Cases (Zeile 403): „Dient dem Vergleich“ nennt keine Folge bei Abweichung; das Replay gesicherter Kommandos unter neuen Regeldaten fehlt.
- [RECOMMENDED] Interactions, Dependencies: Investitionen und Grundsätze fehlen als Kommando-Quellen, obwohl Regel 11 jede Änderung von außen als Kommando verlangt.
- [RECOMMENDED] Edge Cases (Zeile 421): Der Deckel von 3 Eingriffen steht gegen MVP-Punkt 4 (Nachweis je Maßnahme); gerade die späteren Maßnahmen bleiben ohne Nachweis.
- [RECOMMENDED] Core Rule 13, Edge Cases (Zeile 421): Das Nachholen sperrt Kommandos (bis rund 192 s bei 100 Tagen), Zeile 421 nennt eine Sperre einen Bruch des Konzepts. Die Ausnahme braucht eine Begründung.
- [RECOMMENDED] Core Rule 6: Der Terminkalender hat kein Storno für geplante Ereignisse.
- [RECOMMENDED] Formulas, Open Questions: Kein Speicherbudget für Log, Zwischenstände und Indexzähler.
- [RECOMMENDED] Edge Cases (Zeile 388), UI Requirements: Liegt die Uhr hinter der Spielzeit, steht die Welt ohne Meldung.
- [RECOMMENDED] Core Rule 7, Formel rund_div: Sättigung bei Addition und Subtraktion ohne Helfer und AC; `fest_div` ohne Überlaufprüfung.
- [RECOMMENDED] Tuning Knobs (Zeile 483), Game Feel (Zeile 499): Widerspruch bei 120 Hz zwischen „jedes Bild überzieht“ und „höchstens `c_max_us`“; die Reserve zählt im Modell als belegt, ist aber keine Arbeit.
- [RECOMMENDED] Acceptance Criteria: AC-54 ohne Schwelle, AC-53 ohne Versuchszahl, AC-02 ohne Scan-Regeln, AC-22 „getrennt“ unscharf. Keine AC für die verworfene Prognose bei verstecktem Tab, die Grenzen aus Zeile 411 und die Sättigung des Fehlerzählers.
Reviewed-Content-Hash: design/gdd/simulationskern.md 6d9ace8cd0f487e8dfb305c4c7cb24c36b9e3b7a
Reviewed-Content-Hash: design/registry/entities.yaml e91926c7ba04a9e357a88d4a1d609e39955a9441
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md a63d8fba9b7142eeb43791f061e2e1533c429b43
Reviewed-Content-Hash: design/gdd/game-concept.md ddc2fc729e3f9d3d255cb264780c2f5e3be59c6f
Reviewed-Content-Hash: design/gdd/systems-index.md 8676c8bbdb550ca2800fd1928448b426a3c6fb98

## Review — 2026-11-08 — Verdict: NEEDS REVISION
Review mode: lean · Workflow: full
Scope signal: XL
Specialists: none (lean)
Blocking items: 4 | Recommended: 21
Summary: Re-Review der Überarbeitung, unabhängig von deren Autor. Von den 7 Blockern sind 4 behoben (Uhr, Tag-Schema, Budget-Rangfolge, Kausal-Tags), 3 nur teilweise (IDs, Journal, Öffnen), und die Überarbeitung bringt neue Lücken in den Regeln 11, 15, 16, 17 und 26. Alle 8 Abschnitte sind vorhanden, die Registry zeigt keine Abweichung (9 Begriffe, 46 Zeilen), und alle Formeln stimmen beim Nachrechnen bis auf den Horizont in Zeile 360. Das Verdikt stammt allein aus der Hauptprüfung, in `lean` läuft kein creative-director.
Prior verdict resolved: No (4 von 7 Blockern behoben, 3 teilweise; von 12 Empfehlungen ist keine erledigt)
Findings:
- [BLOCKING] Core Rules 9, 16, AC-13, AC-55: Bereich 1 hat je Besitzer einen einzigen Zähler für alle Entitäten aus Ereignissen. Ein Eingriff, der eine Ladung mehr erzeugt, verschiebt die `quelle` aller späteren Entitäten dieses Besitzers auf unbeteiligten Linien und damit deren Ziehungen; „Folge des Eingriffs“ trifft dort nicht zu, das Ergebnis enthält Zufallsrauschen.
- [BLOCKING] Core Rule 26, Edge Cases (Zeilen 394, 396, 403), AC-45: Die Journal-Wiedergabe ist lückenhaft. Ein neuer Tab beansprucht seine Generation erst beim ersten Schreiben, zwei Tabs können denselben Log-Index ins Journal schreiben; das Laden filtert nicht nach Generation, regelt keine Duplikate, kappt nicht hinter einem beschädigten Eintrag und legt nicht fest, was bei anderen Regeldaten mit Einträgen geschieht, deren Log-Index nicht mehr passt.
- [BLOCKING] Core Rules 11, 14, 15, 16, AC-60: Eingriffs-ID und Entitäts-IDs werden bei der Annahme vor dem Journal vergeben, bei `nicht_gesichert` wird nur der Log-Index frei. Ein abgelehntes Kommando ändert also Zähler und Prüfsumme, gegen Regel 14; offen ist auch, wie die Wiedergabe die Zähler fortschreibt.
- [BLOCKING] Core Rule 17, AC-62, AC-63: `zuletzt_aktiv` wird nur in Live und ohne Schreibpunkt beim Eintritt geschrieben. Ein Reload in der ersten Minute nach dem Öffnen gilt als neuer Besuch, ein zweiter Eingriff schließt dann das Fenster des ersten nach Sekunden; Zeit im Nachholen zählt ebenfalls als „ohne Rechnen“. Offen ist zudem, ob der Hauptwert vor oder nach der Wirkung des neuen Eingriffs gesichert wird.
- [RECOMMENDED] Tuning Knobs (Zeilen 459, 487), Edge Cases (Zeile 410): Empfehlung 1 verschärft. Regel 25 rechnet Live in Zeitscheiben, die Grenze liegt also bei rund 7492 statt 14 409; der Platzhalter 10 000 (auch in der Registry) ergibt 6,7 s Rückstand und fällt aus Live.
- [RECOMMENDED] Formel prognose_rechenzeit (Zeile 360), Tuning Knobs (Zeile 479): ⌊100000 / 16667⌋ ist 5, die Formel ergibt 2880 s; der Text rechnet mit 6 Bildern und nennt 3628 s.
- [RECOMMENDED] Core Rules 11, 13: KI-Kommandos werden beim Eintrag geprüft, wirken aber in Phase 255; spätere Ereignisse derselben Sekunde können sie ungültig machen.
- [RECOMMENDED] Core Rule 15: Offen ist, ob KI-Maßnahmen Eingriffs-IDs erhalten. Mit demselben Zähler kollidieren neu berechnete IDs im Kontrollverlauf mit den übernommenen IDs der Spielerkommandos.
- [RECOMMENDED] Core Rule 17, Tuning Knobs (Zeile 470): `fenster_min_s` ist keine Untergrenze, ein neuer Eingriff schließt früher. Bei Besuchen im Abstand unter 4 Stunden entsteht das Ergebnis nahe 0, das die Tabelle als Fehlerfall nennt.
- [RECOMMENDED] Core Rules 11, 13, States and Transitions: Laden erlaubt keine Kommandos, die Wiedergabe läuft aber dort; offen sind der Zustand der Wiedergabe, die Bedeutung von „Bestätigung“ im Web und der Grund für ein zweites Kommando während des Wartens.
- [RECOMMENDED] Edge Cases (Zeilen 411, 423), AC-56: Erschöpfte Bereiche wirken still, die Welt hört ohne Meldung auf, Entitäten anzulegen; jeder Bereich hat 2^22 IDs. AC-56 prüft nur das Ende von Bereich 1 und nennt es „dieser Besitzer“.
- [RECOMMENDED] Core Rule 25: „Zwischenstände“ der Prognose und aus Regel 17 sind verschiedene Dinge unter einem Namen; das Ersetzen einer laufenden Prognose durch eine neue fehlt.
- [RECOMMENDED] Cross-References: `game-concept.md` Zeile 267 und `systems-index.md` Zeile 95 nennen Kausal-Tags noch als Zuordnung, gegen Regel 19.
- [RECOMMENDED] Acceptance Criteria: AC-17 nennt `zuletzt_aktiv` nicht, AC-35 spricht noch vom nächsten Laden, AC-62 gilt ohne Bezug zum Schreibtakt nicht an der Grenze.
- [RECOMMENDED] Formel kontroll_rechenzeit: Empfehlung des ersten Reviews offen, keine Zielzeit bis zum Nachweis.
- [RECOMMENDED] Core Rule 11, Edge Cases (Zeile 403): Empfehlung des ersten Reviews offen, keine Folge bei Abweichung der KI-Einträge.
- [RECOMMENDED] Interactions, Dependencies: Empfehlung des ersten Reviews offen, Investitionen und Grundsätze fehlen als Kommando-Quellen.
- [RECOMMENDED] Edge Cases (Zeile 421): Empfehlung des ersten Reviews offen, Deckel von 3 Eingriffen gegen MVP-Punkt 4.
- [RECOMMENDED] Core Rule 13, Edge Cases (Zeile 421): Empfehlung des ersten Reviews offen, Sperre während des Nachholens ohne Begründung.
- [RECOMMENDED] Core Rule 6: Empfehlung des ersten Reviews offen, kein Storno im Terminkalender.
- [RECOMMENDED] Formulas, Open Questions: Empfehlung des ersten Reviews offen, kein Speicherbudget; Tag-Listen, zwei Zwischenstände und Journal verschärfen es.
- [RECOMMENDED] Edge Cases (Zeile 388), UI Requirements: Empfehlung des ersten Reviews offen, keine Meldung bei Uhr hinter der Spielzeit.
- [RECOMMENDED] Core Rule 7, Formel rund_div: Empfehlung des ersten Reviews offen, Sättigung bei Addition und Subtraktion, `fest_div` ohne Überlaufprüfung.
- [RECOMMENDED] Tuning Knobs (Zeile 486), Game Feel (Zeile 502): Empfehlung des ersten Reviews offen, 120 Hz widersprüchlich; bei 8000 µs Arbeit überzieht nicht jedes Bild.
- [RECOMMENDED] Acceptance Criteria: Empfehlung des ersten Reviews offen, AC-54 ohne Schwelle, AC-53 ohne Versuchszahl, AC-02 ohne Scan-Regeln, AC-22 unscharf; keine AC für die verworfene Prognose und die Sättigung des Fehlerzählers.
Reviewed-Content-Hash: design/gdd/simulationskern.md fc8c79ecfb67557877434c656e397be6004bbab8
Reviewed-Content-Hash: design/registry/entities.yaml 5ae07395062de6c5f07b5127f5afab3033ac9c6f
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md a63d8fba9b7142eeb43791f061e2e1533c429b43
Reviewed-Content-Hash: design/gdd/game-concept.md ddc2fc729e3f9d3d255cb264780c2f5e3be59c6f
Reviewed-Content-Hash: design/gdd/systems-index.md 07b75d53c903bf48076ad12a48561306200c2a9c
Reviewed-Content-Hash: design/gdd/weltdaten.md 0adfd8e8f7c644a774d7f1ef8e7076c17af06fa2

## Review — 2026-11-09 — Verdict: NEEDS REVISION
Review mode: lean · Workflow: full
Scope signal: XL
Specialists: none (lean)
Blocking items: 4 | Recommended: 29
Summary: Re-Review nach der Überarbeitung und den drei Spikes vom 2026-11-09, die Spike-Werte wurden gegen Roh-JSON, Ledger und Prüfaufbau geprüft. Alle 8 Abschnitte sind vorhanden, alle 16 Formeln stimmen, die Registry zeigt keine Abweichung (17 Begriffe, 47 Zeilen), und die 4 Blocker des letzten Reviews sind behoben. Die neuen Blocker liegen dort, wo die Entscheidungen nach den Spikes noch nicht im Regelwerk angekommen sind: Fensterdeckel, Generationsfilter des Journals, Umfang des bestätigten Speichers und das Warten auf die Bestätigung. Das Verdikt stammt allein aus der Hauptprüfung, in `lean` läuft kein creative-director.
Prior verdict resolved: Ja für alle 4 Blocker (Bereich 1 mit Restpunkt als Empfehlung); von 21 Empfehlungen sind 3 erledigt, 3 teilweise, 15 offen
Findings:
- [BLOCKING] Core Rules 17, 19, Acceptance Criteria: `fenster_max_s` fehlt im Regelwerk. Regel 17 sichert den Hauptwert nur beim Öffnen oder neuen Eingriff, die Kontrolle endet aber nach `kontroll_rechenzeit` bei 48 Stunden; nach 9 Tagen vergleicht die Differenz zwei Zeitpunkte. Es fehlen Fensterende, Bezugspunkt des Deckels, Sicherung des Hauptwerts im Nachholen und eine AC; Regel 19 sagt noch, der Spike entscheide.
- [BLOCKING] Core Rule 26, AC-66: Der Generationsfilter verliert bestätigte Kommandos. Gen 4 bestätigt Eintrag 101 und schließt, Gen 5 sichert im Nachholen vor dessen Zeitstempel mit Log-Index 100, Gen 6 verwirft Eintrag 101 wegen 4 < 5, ohne Meldung. AC-66 schreibt das Verhalten fest.
- [BLOCKING] Core Rules 17, 26, Edge Cases (Zeilen 402, 420): Nur das Journal hat einen bestätigten Speicher. Offen sind Generation (tabübergreifend lesbar, `user://` liest nur beim Start aus IndexedDB), `zuletzt_aktiv` und Zielzeit, die Plätze vor dem Kürzen des Journals und der Zwischenstand vor dem ersten Eingriff. Nach Spike 3 (0 von 68, 8 von 74 beim Verlassen) lautet der Nachweis sonst oft „nicht ermittelt“.
- [BLOCKING] Core Rule 11, States and Transitions: Das Warten auf `oncomplete` ist nicht definiert. Es fehlen eine Frist, wenn IndexedDB nie antwortet, das Verhalten bei verstecktem Tab mit offener Transaktion und bei Rückstand über `live_rueckstand_max_s` sowie der Ablehnungsgrund für ein zweites Kommando.
- [RECOMMENDED] Core Rule 26, AC-66: Generation beanspruchen sowie Prüfen und Anhängen brauchen je eine einzige Transaktion, sonst bleiben Races zwischen Tabs.
- [RECOMMENDED] AC-52, Tuning Knobs (Zeile 481): „JA“ widerspricht dem Roh-Status `NICHT GEMESSEN` und der eigenen Regel in Zeile 636 zu Werten unter dem Zehnfachen der Timer-Auflösung.
- [RECOMMENDED] Formulas (Zeilen 242, 267), Tuning Knobs (Zeile 480): „Kern allein 8 µs“ überzeichnet. `last.gd` ist laut Kopf „Kein Kern“ und enthält keine Tag-Listen, keinen Sekundenzähler, keinen Puffer, keine Bewegungszähler; `c_e_us` 38 nutzt 98,8 % des Budgets.
- [RECOMMENDED] AC-27, AC-28: Die Fixture mischt die Dichten 2880/347 und `q_ns` 11574; Eingaben je Erwartungswert nennen.
- [RECOMMENDED] Edge Cases (Zeile 394): „belegt“ ist zu stark. Der unbestätigte Weg A bestand ebenfalls 10 von 10, der Versuch trennt die Wege nicht; das Schließen stützt sich auf die Durchführung von Hand.
- [RECOMMENDED] Kopf (Zeile 6), Formulas (Zeilen 118, 163, 210): Veraltete Aussagen zu Testvektoren, `HashingContext` und Last Verified.
- [RECOMMENDED] Dependencies, AC-02: Der Journal-Speicher fehlt als asynchroner Host-Eingang; der Scan erfasst `JavaScriptBridge` nicht.
- [RECOMMENDED] Registry, Systemindex: `fenster_max_s` fehlt in der Registry; der Index nennt „Needs Revision“, der GDD-Kopf „In Review“.
- [RECOMMENDED] Edge Cases (Zeile 395): Normales Schließen zählt als Versuch bei `kontroll_versuche_max`; wann der Versuchszähler gesichert wird, ist offen.
- [RECOMMENDED] Tuning Knobs: Klasse-B-Fensterwerte beim Fensterstart festschreiben, sonst passen Hauptwert und Kontrolle nach einer Änderung nicht zusammen.
- [RECOMMENDED] Core Rule 16: Bereich 1 hat je Besitzer einen Zähler; ein KI-Stammobjekt mehr verschiebt spätere Ziehungen. Entscheiden, ob das als Folge des Eingriffs hinnehmbar ist.
- [RECOMMENDED] Core Rules 11, 13: Offen aus dem letzten Review, KI-Kommandos werden beim Eintrag geprüft und wirken in Phase 255.
- [RECOMMENDED] Core Rule 15: Offen, Eingriffs-IDs von KI-Maßnahmen.
- [RECOMMENDED] Core Rule 17, Tuning Knobs (Zeile 470): Offen, `fenster_min_s` ist keine Untergrenze.
- [RECOMMENDED] Core Rule 25: Offen, Doppelbegriff „Zwischenstände“ und Ersetzen einer laufenden Prognose.
- [RECOMMENDED] Cross-References: Offen, `game-concept.md` Zeile 267 und `systems-index.md` Zeile 95 nennen Kausal-Tags als Zuordnung.
- [RECOMMENDED] Formel kontroll_rechenzeit: Offen, keine Zielzeit bis zum Nachweis.
- [RECOMMENDED] Core Rule 11, Edge Cases (Zeile 403): Offen, keine Folge bei Abweichung der KI-Einträge.
- [RECOMMENDED] Interactions, Dependencies: Offen, Investitionen und Grundsätze als Kommando-Quellen.
- [RECOMMENDED] Edge Cases (Zeile 421): Offen, Deckel von 3 Eingriffen gegen MVP-Punkt 4.
- [RECOMMENDED] Core Rule 13, Edge Cases (Zeile 421): Offen, Sperre während des Nachholens ohne Begründung.
- [RECOMMENDED] Core Rule 6: Offen, kein Storno im Terminkalender.
- [RECOMMENDED] Formulas, Open Questions: Offen, kein Speicherbudget.
- [RECOMMENDED] Edge Cases (Zeile 388), UI Requirements: Offen, keine Meldung bei Uhr hinter der Spielzeit.
- [RECOMMENDED] Core Rule 7, Formel rund_div: Offen, Sättigung bei Addition und Subtraktion, `fest_div` ohne Überlaufprüfung.
- [RECOMMENDED] Tuning Knobs (Zeile 486), Game Feel (Zeile 502): Offen, 120 Hz widersprüchlich.
- [RECOMMENDED] Core Rules 11, 13, States and Transitions: Teilweise, „Bestätigung“ ist geklärt, der Zustand der Wiedergabe beim Laden nicht.
- [RECOMMENDED] Edge Cases (Zeile 411): Teilweise, AC-56 ist korrigiert, erschöpfte Bereiche wirken weiter still.
- [RECOMMENDED] Acceptance Criteria: Teilweise, AC-53 und AC-54 sind gefüllt; AC-02 ohne Scan-Regeln, AC-22 unscharf, keine AC für die verworfene Prognose und die Sättigung des Fehlerzählers.
Reviewed-Content-Hash: design/gdd/simulationskern.md 34936c196645b486a585dc17bb478d71b46f0402
Reviewed-Content-Hash: design/registry/entities.yaml 422ee4f97cbcec26b3b6c93c653fd16454692abb
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md a63d8fba9b7142eeb43791f061e2e1533c429b43
Reviewed-Content-Hash: design/gdd/game-concept.md 98d0284e299bc6f2b405dd07c9215d154bf7f965
Reviewed-Content-Hash: design/gdd/systems-index.md 22e6c78b82fe37e03177f4c5cf5e30068de89cdd
Reviewed-Content-Hash: design/gdd/weltdaten.md ef83279d9054b256128c057e7619107f831e9fb0
Reviewed-Content-Hash: prototypes/simulationskern-spike-2026-11-09/SPIKE-NOTE.md 2a8c60658e29e16c99974aaf3fe61140c30e7a56
Reviewed-Content-Hash: prototypes/simulationskern-spike2-2026-11-09/SPIKE-NOTE.md d33fad0ba2212adc41160591b8648c8da1250bc3
Reviewed-Content-Hash: prototypes/simulationskern-spike3-2026-11-09/SPIKE-NOTE.md 4018ba801090a35dd9a2d0c6a71d799de362e444

## Überarbeitung und Freigabe — 2026-11-13 — kein Review
Die vier Blocker des Re-Reviews vom 2026-11-09 sind ohne neuen Lauf behoben (Nutzerregel: höchstens ein Re-Review je GDD). Ein Teil war schon vor dem Commit 5e09e78 im GDD überarbeitet (Regeln 11, 17, 19, 26, AC-66, AC-70 bis AC-75). Deshalb weicht der Stempel oben vom Inhalt ab. Die Reste am 2026-11-13 hat der Nutzer je Blocker freigegeben:
- Fensterdeckel (Regeln 17, 19): Erledigt durch das Fensterende `fenster_max_s` nach der Spielzeit des Zwischenstands, festgeschrieben beim Anlegen, wirksam auch im Nachholen (AC-70). Neu: Die Marke `zwischenstand_hier` trägt diesen Wert, bei der Neuanlage aus der Wiedergabe gilt er (AC-76).
- Generationsfilter des Journals (Regel 26, AC-66): Erledigt durch `journal_basis` statt der Generation des Platzes; AC-71 spielt das Szenario des Reviews durch (Eintrag 101 aus Generation 4 wirkt). Kein Rest.
- Umfang des bestätigten Speichers (Regeln 17, 26, Edge Cases): Erledigt durch Generation, `zuletzt_aktiv` und Zielzeit in IndexedDB mit `oncomplete`, Kürzen des Journals erst nach beiden bestätigten Plätzen (AC-75), Neuanlage des Zwischenstands aus der Marke (AC-72). Neu: Bis die Zielzeit eines endenden Fensters bestätigt ist, rechnet der Kern nicht; Scheitern oder Fristablauf führt nach Pausiert mit „Sichern hängt“; für `zuletzt_aktiv` gilt der zuletzt bestätigte Wert. Der Edge Case zum gescheiterten Schreiben nennt die vorher bestätigten Werte (AC-77).
- Warten auf die Bestätigung (Regel 11, Zustandstabelle): Erledigt durch `journal_frist_ms`, `wartet_auf_sicherung` und das Verhalten bei Rückstand (AC-73, AC-74). Neu: Die Zeile Live der Zustandstabelle zeigt das Warten; ein Satz unter der Tabelle regelt den versteckten Tab, in dem die Frist ruht (AC-78).
- Registry: `fenster_max_s` (172 800) neu in `design/registry/entities.yaml` (Empfehlung des Reviews).

Der Nutzer hat das GDD danach freigegeben. Statuszeile und Zeile 1 im Systemindex stehen auf Approved. Die übrigen 28 Empfehlungen des Re-Reviews sind offen. Die Vertragsänderungen für das Spielstand-GDD stehen im Notizordner der Sessions.
Content-Hash nach der Überarbeitung: design/gdd/simulationskern.md fa3c319192316a7692eda89af64f5a4e8b10f691
