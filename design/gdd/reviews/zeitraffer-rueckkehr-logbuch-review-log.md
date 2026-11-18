## Review — 2026-11-18 — Verdict: NEEDS REVISION
Review mode: lean · Workflow: standard
Scope signal: L
Specialists: none (lean)
Blocking items: 3 | Recommended: 8
Summary: Erstes Review in eigener Session. Pflichtabschnitte vollständig (6/6; Player Fantasy und Tuning Knobs bei `standard` nur advisory). F1, F2, F4, F5 (Beispiele), F7 und die Game-Feel-Zeiten (1 650 / 2 250 ms gegen Nachweis) sind nachgerechnet und korrekt. Die Registry zeigt in 35 Zeilen keinen Konflikt; die Treffer auf `halt_s` und `stufe` sind Teilstring- oder Fremdtreffer. Drei Blocker: Der Weg Rückkehr → Logbuch umgeht die Folge der Entscheidungs-Oberfläche, AC-8 hängt an `t0`, und die Grenze „seit dem letzten Besuch mit Rückkehr-Ansicht“ wird nirgends gespeichert. Gelesen wurde `entscheidungs-oberflaeche.md` im uncommitteten Entwurfsstand einer anderen Session (Hash unten).
Prior verdict resolved: First review
Findings:
1. [BLOCKING] States and Transitions, Regeln 13 und 14: Hochziehen führt über Logbuch nach Ruhe, ohne „Ende der Rückkehr“ zu melden. Damit fehlen Abrechnungsbogen nach einem Stichtag und Brennpunktliste (Entscheidungs-Oberfläche Regel 18), und die Leiste bleibt undefiniert. Meldung auch beim Schließen des aus der Rückkehr geöffneten Logbuchs festlegen (oder beim Hochziehen).
2. [BLOCKING] Formulas F3, AC-8: Striche stehen auf Vielfachen von `schritt_s` in Weltzeit, die Zahl hängt also von `t0` und den Intervallgrenzen ab. 86 401 s ab 05:59:59 ergibt 4 oder 5 Striche, 2 419 200 s ab 00:00 mit geschlossenem Intervall 29 (über `striche_max`), 3 599 s über eine volle Stunde 1 Strich (gegen „unter 1 h kein Strich“). Intervall halboffen festlegen, `t0` im AC fixieren, 28 als Obergrenze sicherstellen.
3. [BLOCKING] Regeln 12, 15, 16, Edge Cases (Tab im Lauf über `besuch_pause_s` versteckt), AC-28: Der Zeitpunkt „letzter Besuch mit Rückkehr-Ansicht“ (Kopf „Seit …“, Filter „Neu“) wird nicht gespeichert. Der Schlüssel `logbuch` (F7) hält nur Zeilen und ein Kennzeichen; Spielstand kennt nur `zuletzt_aktiv`, beim abgebrochenen Besuch der falsche Wert. Feld, Schlüssel und Fortschreibung festlegen.
- [RECOMMENDED] Formulas F5: In der Output Range ergibt `abw_s · q_ns · wand_pct / 10^11` Sekunden; davon wird `lauf_max_ms` abgezogen (Faktor 10³). Das Beispiel stimmt.
- [RECOMMENDED] Acceptance Criteria, Dependencies: AC-13 hängt am Spielstand-Nachzug (Regel 6), AC-17 und AC-19 am Karte-Nachzug „Ende der Einsetz-Folge“; keines ist als vorläufig markiert. Die Dependencies-Zeile Spielstand nennt Kern Regel 26 für `logbuch`, Regel 18 dagegen Spielstand Regel 6; eines wählen.
- [RECOMMENDED] Regel 8: Sichtbarkeit von Leiste und Sheets der Entscheidungs-Oberfläche in Aufholen und Einsetzen ist undefiniert; Regel 8 deckt nur den Lauf ab, 17 sagt „Lauf und Rückkehr“.
- [RECOMMENDED] Visual/Audio, Regel 5, F5: Der Läufer hält ab rund 2,6 Tagen, bei 100 Tagen etwa 3 min. Das widerspricht der Art Bible („höchstens 5 s, unabhängig von der Abwesenheit“), obwohl das GDD „Keine Ausnahme zur Art Bible“ sagt. Ausnahme benennen oder Open Question 9 entscheiden. Die Strichregel über 28 Tagen ändert Art Bible Z. 85 und braucht deren Nachzug.
- [RECOMMENDED] UI Requirements (Quelle der Ereigniszeilen), Edge Cases: Die Zeile „Beendet“ eines abgelehnten Ereignisses kommt aus der Lesesicht und fehlt nach einer Abwesenheit über `nachlauf_s` (259 200 s); dafür gibt es keinen Edge Case.
- [RECOMMENDED] Regel 9, Regel 2, F6: Es fehlt, dass sich ohne Lauf (reduzierte Bewegung, `abw_s` < `lauf_min_s`) kein Abnehmer anmeldet bzw. `zeitraffer_us` 0 ist; AC-10 prüft nur den Tipp.
- [RECOMMENDED] UI Requirements (Logbuch), F7: Die Unterzeile „letzte 7 Tage“ stimmt nur für die Zeilen; 21 Nachweis-Fenster reichen je nach Besuchsrhythmus 3,5 bis 21 Tage zurück.
- [RECOMMENDED] Regel 18, Edge Cases: Bei Wiedergabe nach einem Platz-Rückfall ist nicht festgelegt, ob Zusammenfassungen erneut kommen und wie doppelte Zeilen vermieden werden.
- [NICE-TO-HAVE] F3 nutzt `ceil`, keine Hilfsfunktion des Kerns; `accessibility_live` (Godot 4.7) ungeprüft, kein Engine-Reference importiert; Karte nennt den Tipp „Lauf beenden“, dieses GDD „Tipp im Lauf“; Regel 1 belegt „Öffnen“ mit Kern Regel 17, die den Besuchsbeginn nicht direkt definiert.
Blocker behoben (2026-11-18, Autoren-Session, Nutzerentscheidungen):
1. Regel 14, States and Transitions, AC-37: Ein aus der Rückkehr hochgezogenes Logbuch trägt den Merker `aus_rueckkehr`; erst sein Schließen meldet „Ende der Rückkehr“ (höchstens einmal je Besuch). Logbuch über „Logbuch öffnen“ meldet nichts; neues „Öffnen“ bei offenem Logbuch meldet nichts.
2. F3, AC-8: Striche im halboffenen Intervall `t0 < k · schritt_s ≤ t0 + abw_s`, Zahl `ab_div(t0+abw_s, schritt_s) − ab_div(t0, schritt_s)` ≤ ceil(abw_s/schritt_s) ≤ 28; unter 3 600 s fest 0. AC-8 fixiert `t0` = 0, dazu `t0` = 21 599 (5 Striche) und `t0` = 3 599 (0).
3. Neue Regel 18a, Regel 12, F7, Edge Cases, AC-28, AC-38: Abschnitt `logbuch` hält `gesehen_bis_s` (springt beim Erscheinen der Rückkehr-Ansicht auf die Zielzeit, rückt in Ruhe und Logbuch je Sichern vor, steht in Lauf bis Einsetzen still) und `neu_ab_s` (:= `gesehen_bis_s` beim Öffnen). Kopf, Blöcke und Filter „Neu“ lesen `neu_ab_s`; abgebrochener Besuch rückt nichts vor.
Empfehlungen nicht bearbeitet. Re-Review steht aus.
Reviewed-Content-Hash: design/gdd/zeitraffer-rueckkehr-logbuch.md b1ea51d1112e089edede7fa2fa89e46cf62cdc09
Reviewed-Content-Hash: design/registry/entities.yaml 416cf2edbceb5fad6c2e7bbd921fa9b68f511d94
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/simulationskern.md c387a3bf1954ceb4eafdcbb27bb72fd0c4af33fb
Reviewed-Content-Hash: design/gdd/spielstand.md 6fc8edc2ca38f6f1264efe3fb2d22901bf83a69e
Reviewed-Content-Hash: design/gdd/nachweis.md 03f02f98371526d5a77f51f688a60f419857c5fd
Reviewed-Content-Hash: design/gdd/entscheidungs-oberflaeche.md 214cbf7c7e5ee87ce4a2642eed3b16f29f606f31
Reviewed-Content-Hash: design/gdd/ereignisse.md 0704d22e242cce18065447e6f01861de4d6f7c30
Reviewed-Content-Hash: design/gdd/karte-und-netzdarstellung.md b50994a82398203db10423c2f0a2ba591893e820
Reviewed-Content-Hash: design/gdd/wirtschaft-und-abrechnung.md 7bda82c5d68248ab3075f008ab592f5b5c768104
Reviewed-Content-Hash: design/gdd/ki-reederei.md bc8bc07d8fdf2dc338fc602bc8b3c0585613dd7a
Reviewed-Content-Hash: design/gdd/game-concept.md 0abbf5c38bcd7dadff88697f320ff1fa41dc8e63
Reviewed-Content-Hash: design/art/art-bible.md e734cf3ce413dccc634b43ca0dfd2c76df0bce19

## Review — 2026-11-18 — Verdict: APPROVED
Review mode: lean · Workflow: standard
Scope signal: L
Specialists: none (lean)
Blocking items: 0 | Recommended: 6 neu, 8 weiter offen
Summary: Re-Review des ganzen GDD in eigener Session. Die drei Blocker sind behoben. Zu Blocker 1: Regel 14, Zustandstabelle und AC-37 sind schlüssig. Zu Blocker 2: F3 ist halboffen, alle 11 Werte in AC-8 sind nachgerechnet, und die Grenze von 28 Strichen hält in allen drei Stufen. Zu Blocker 3: Regel 18a, F7 und AC-38 legen `gesehen_bis_s` und `neu_ab_s` fest. Die Registry zeigt in 37 Trefferzeilen keinen Konflikt. F1, F2 und F5 sind nachgerechnet. Es gibt keine neuen Blocker; die übrigen Lücken sind Empfehlungen. Gelesen wurde `entscheidungs-oberflaeche.md` im uncommitteten Entwurfsstand (Hash unten). Status in GDD und Systemindex nicht geändert; die Freigabe liegt beim Nutzer.
Prior verdict resolved: Yes
Findings:
- [RECOMMENDED] Dependencies (Zeile Entscheidungs-Oberfläche), Cross-References: Beide nennen nur „Knopf oder Wischen“. Das Schließen des Logbuchs mit Merker `aus_rueckkehr` fehlt (Regel 14). In 17 fehlt es ebenso: Regel 18, Interactions und Dependencies. Das ist ein Nachzug über OQ-7 von 17.
- [RECOMMENDED] Interactions, Regel 18a: 17 Regel 18 und Wirtschaft und Abrechnung (UI Requirements, AC-48) sagen „seit dem letzten Besuch“, legen die Grenze aber nicht fest. 16 besitzt die Grenze `neu_ab_s`, bietet sie aber nicht als Lesung an. Nach einem abgebrochenen Besuch können der Abrechnungsbogen und der Kopf des Halbblatts deshalb verschiedene Zeiträume abdecken.
- [RECOMMENDED] Regel 18a: Der Zustand Rückkehr (Halbblatt offen) steht weder bei „rückt vor“ noch bei „steht still“. Damit ist offen, ob Zeilen, die bei offenem Halbblatt entstehen, im nächsten Besuch als „Neu“ zählen.
- [RECOMMENDED] Regel 12, UI Requirements: Nach einem abgebrochenen Besuch rechnet die Unterzeile „{Abwesenheit}“ ab dem neuen `t0`, der Kopf „Seit …“ aber ab `neu_ab_s`. Festlegen, welche Spanne die Unterzeile zeigt.
- [RECOMMENDED] Edge Cases, F7: Wann das Kennzeichen „verworfen“ im Schlüssel `logbuch` zurückgesetzt wird, steht nirgends.
- [RECOMMENDED] AC-28: Die Formulierung „auf dem Wert vor dem abgebrochenen Besuch“ ist für `neu_ab_s` zweideutig. Besser: `gesehen_bis_s` = `neu_ab_s` = G.
- [RECOMMENDED] Weiter offen aus dem ersten Review, alle 8 unverändert: Einheitenfehler in F5 (Output Range ergibt Sekunden, abgezogen werden ms); AC-13, AC-17 und AC-19 ohne Kennzeichen „vorläufig“ und die doppelte Regelangabe in der Spielstand-Zeile; Regel 8 für Aufholen und Einsetzen, jetzt auch für die Sichtbarkeit der Leiste im Logbuch mit `aus_rueckkehr` (17 AC-22: verdeckt bis „Ende der Rückkehr“); Halt des Läufers gegen die Art Bible („Keine Ausnahme“); „Beendet“ aus der Lesesicht nach mehr als `nachlauf_s`; kein Abnehmer und `zeitraffer_us` 0 ohne Lauf; Unterzeile „letzte 7 Tage“; Wiedergabe nach einem Platz-Rückfall.
- [NICE-TO-HAVE] Weiter offen: `ceil` ohne Hilfsfunktion des Kerns; `accessibility_live` ungeprüft; Benennung „Tipp im Lauf“ und „Lauf beenden“; Regel 1 und Kern Regel 17.
Reviewed-Content-Hash: design/gdd/zeitraffer-rueckkehr-logbuch.md 94f7eb712928527c037c80641dca5341ed5367ef
Reviewed-Content-Hash: design/registry/entities.yaml 416cf2edbceb5fad6c2e7bbd921fa9b68f511d94
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/simulationskern.md c387a3bf1954ceb4eafdcbb27bb72fd0c4af33fb
Reviewed-Content-Hash: design/gdd/spielstand.md 6fc8edc2ca38f6f1264efe3fb2d22901bf83a69e
Reviewed-Content-Hash: design/gdd/nachweis.md 03f02f98371526d5a77f51f688a60f419857c5fd
Reviewed-Content-Hash: design/gdd/entscheidungs-oberflaeche.md 214cbf7c7e5ee87ce4a2642eed3b16f29f606f31
Reviewed-Content-Hash: design/gdd/ereignisse.md 0704d22e242cce18065447e6f01861de4d6f7c30
Reviewed-Content-Hash: design/gdd/karte-und-netzdarstellung.md b50994a82398203db10423c2f0a2ba591893e820
Reviewed-Content-Hash: design/gdd/wirtschaft-und-abrechnung.md 7bda82c5d68248ab3075f008ab592f5b5c768104
Reviewed-Content-Hash: design/gdd/ki-reederei.md bc8bc07d8fdf2dc338fc602bc8b3c0585613dd7a
Reviewed-Content-Hash: design/gdd/game-concept.md 0abbf5c38bcd7dadff88697f320ff1fa41dc8e63
Reviewed-Content-Hash: design/art/art-bible.md e734cf3ce413dccc634b43ca0dfd2c76df0bce19
