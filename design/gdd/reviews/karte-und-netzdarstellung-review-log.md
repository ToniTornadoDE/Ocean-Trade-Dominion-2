# Review-Log: Karte und Netzdarstellung

## Review — 2026-11-17 — Verdict: NEEDS REVISION
Review mode: lean · Workflow: standard
Scope signal: L
Specialists: keine (Lean-Modus; Urteil des Hauptreviews)
Blocking items: 5 | Recommended: 9
Summary: Gründliches GDD mit zehn nachgerechneten Formeln, 39 prüfbaren Akzeptanzkriterien und sauberen Schnittstellen; Registry ohne Konflikt, Abhängigkeiten in beide Richtungen vorhanden. Blocker sind zwei Widersprüche (Bildrate, Rückfall der Engpass-Marke), zwei Fälle untippbarer Ziele (Linien-Brennpunkt verdeckt Häfen, Häfen im gesperrten oberen Rand; trifft Säule 2) und eine unvollständige Formel (`stauchung_x`).
Prior verdict resolved: First review
Findings:
- [BLOCKING] Core Rules / Formulas `bildrate`: Regel 16 lässt die Karte ohne fahrende eigene Rümpfe ruhen; Formel, AC-8 und AC-33 geben bei nur fremden fahrenden Rümpfen 1 Bild/s.
- [BLOCKING] Formulas `treffer`: Eine Linie mit Brennpunkt hat Rang 1 und d(Linie) ≤ d(Hafen), weil ihr Bogen am Hafenkern beginnt; ein Tipp auf jeden Hafen dieser Linie meldet die Linie, der Hafen ist nicht tippbar.
- [BLOCKING] Core Rules 3 / `massstab_ue` / `nah_versatz`: Die Kartenfläche schließt `rand_oben` nicht aus; Häfen mit Referenz-y unter etwa 29 liegen in Übersicht und Nahsicht im gesperrten Rand. Regel 3 und die UI-Zonen definieren die Kartenfläche verschieden; AC-28 prüft nur die Seitenränder.
- [BLOCKING] Edge Cases (Platz): Rückfall der Engpass-Marke („Sektor mit den wenigsten Kollisionen“) widerspricht Engpass und Grundsätze, Platzwahl (Winkelhalbierende nach außen, dann nächstgrößerer Sektor).
- [BLOCKING] Formulas `stauchung_x`: Variable x ist nicht definiert; als Bild-x der Übersicht läge Referenz-x 0 bei etwa 86 dp, AC-10 verlangt 56 dp.
- [RECOMMENDED] Formulas `bildrate`: Bildrate im Lauf (Zeitraffer) nicht festgelegt.
- [RECOMMENDED] Formulas `dichte_stufe`: Hysterese ohne Bezug, wenn die Platzwahl bei jedem Öffnen neu läuft; Bedingung für Stufe 3 mehrdeutig.
- [RECOMMENDED] Core Rules 11: Neue Zeichen im Besuch (Ereignis-Winkel, andere Zahl der Frachtpunkte) ohne neuen Platzwahl-Lauf ungeregelt; für die Engpass-Marke ist es geregelt.
- [RECOMMENDED] Formulas `massstab_ue`: Output Range „etwa 0,55“ passt nicht zu den Variablenspannen (etwa 0,4 möglich) und nicht zur Registry [0,5; 1,5]; AC-1 nennt für 320 × 568 keine Safe Area.
- [RECOMMENDED] Formulas `rumpf_ort`: Einheit von `kartenlaenge` (Weltdaten ×100) gegen dp hier; Bogenlänge nach der Stauchung nicht gleichmäßig. Ort im Referenzraum rechnen, dann umrechnen.
- [RECOMMENDED] Formulas `auto_versatz`: Verhältnis zur harten Klemme der Nahsicht und Rückfahrt nach Ziehen bei offenem Sheet ungeregelt; „sheet_oben unter kf_oben + 44“ mehrdeutig.
- [RECOMMENDED] Game Feel / AC-34: „im selben Bild“ ist bei Bildrate 0 nicht messbar; besser „höchstens 16 ms nach touchend“.
- [RECOMMENDED] Acceptance Criteria AC-4: Schritt „wandern“ der Art-Bible-Folge fehlt; Frachtpunkte wählen vor dem Namen und können Sektor 2 belegen, die Fixture muss das ausschließen.
- [RECOMMENDED] Player Fantasy: kein eigener Abschnitt (bei `standard` nur Hinweis); Inhalt steht im Overview.
- [NICE-TO-HAVE] Dependencies / Cross-References / Visual/Audio / Game Feel: Verweise „Regel 14“ (Grundsatz-Bogen), „Ebenenfolge, Regel 3“ (gemeint Regel 8) und „(F2)“ stimmen nicht.
Reviewed-Content-Hash: design/gdd/karte-und-netzdarstellung.md 6a5a1f633ff90437425c7953416f924929c3a820
Reviewed-Content-Hash: design/registry/entities.yaml 71dea262747f22171c8444e8c3b5300f85c36241
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/weltdaten.md a6486f1d682b6f26947fdce599bd2f645c66c54e
Reviewed-Content-Hash: design/gdd/brennpunkte-und-massnahmen.md 3c3693b891fb864ca7bf6d89b9b51f4065b540ec
Reviewed-Content-Hash: design/gdd/engpass-und-grundsaetze.md e2146da4761cf48e050db1b71671a3e35dd9bb57
Reviewed-Content-Hash: design/gdd/schiffe-und-reisen.md cb03ed4b2e18e6331d81687d8d92c40ee0fa194d
Reviewed-Content-Hash: design/gdd/ereignisse.md 9af52346cb67e475ed607223cae474a7a7b4cadd
Reviewed-Content-Hash: design/gdd/game-concept.md 0abbf5c38bcd7dadff88697f320ff1fa41dc8e63
Reviewed-Content-Hash: design/art/art-bible.md e734cf3ce413dccc634b43ca0dfd2c76df0bce19

## Review — 2026-11-17 — Verdict: APPROVED
Review mode: lean · Workflow: standard
Scope signal: L
Specialists: keine (Lean-Modus; Urteil des Hauptreviews)
Blocking items: 0 | Recommended: 10
Summary: Re-Review nach Commit 930b10a. Alle fünf Blocker sind behoben und nachgerechnet (bildrate, Hafenkreis in treffer, rand_oben in Kartenfläche und massstab_ue 0,790, Rückfall der Engpass-Marke nach Engpass und Grundsätze, x_ue in stauchung_x); Registry ohne Konflikt, keine Altwerte mehr. Neu nur zwei Empfehlungen zur Trefferregel; acht Empfehlungen und ein Hinweis aus dem ersten Review bleiben offen.
Prior verdict resolved: Yes
Findings:
- [RECOMMENDED] Core Rules 15 / Formulas `treffer`: Rumpf am Kai liegt im Hafenkreis; Vorrang gegenüber „Tipp auf Rumpf trifft seine Linie“ festlegen.
- [RECOMMENDED] Formulas `treffer`: Auf 320 × 568 (Hamburg–Rotterdam 32 dp) überlappen die Hafenkreise; eigene Trefferfläche je Hafen etwa 16 dp statt 44 dp. Folge von „keine Untergrenze“, im Dokument nennen.
- [RECOMMENDED] Formulas `massstab_ue`: Output Range „etwa 0,5“ gegen etwa 0,37 bei Extremwerten und Registry [0,5; 1,5] (offen aus Review 1).
- [RECOMMENDED] Offen aus Review 1, unverändert: Bildrate im Lauf; Hysterese `dichte_stufe`; Regel 11 neue Zeichen im Besuch; Einheit `rumpf_ort`; `auto_versatz` „kf_oben + 44“; AC-34 „im selben Bild“; AC-4 Fixture; Player Fantasy (bei `standard` Hinweis).
- [NICE-TO-HAVE] Dependencies / Visual/Audio / Game Feel: Verweise „Regel 14“, „Ebenenfolge, Regel 3“, „(F2)“ weiter falsch.
Reviewed-Content-Hash: design/gdd/karte-und-netzdarstellung.md 42f57657b25b28aa459ed917368f884b6f38381e
Reviewed-Content-Hash: design/registry/entities.yaml e297aba5135628fa7850923c5ced3672cce52b30
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/weltdaten.md a6486f1d682b6f26947fdce599bd2f645c66c54e
Reviewed-Content-Hash: design/gdd/brennpunkte-und-massnahmen.md 3c3693b891fb864ca7bf6d89b9b51f4065b540ec
Reviewed-Content-Hash: design/gdd/engpass-und-grundsaetze.md e2146da4761cf48e050db1b71671a3e35dd9bb57
Reviewed-Content-Hash: design/gdd/schiffe-und-reisen.md cb03ed4b2e18e6331d81687d8d92c40ee0fa194d
Reviewed-Content-Hash: design/gdd/ereignisse.md 9af52346cb67e475ed607223cae474a7a7b4cadd
Reviewed-Content-Hash: design/gdd/game-concept.md 0abbf5c38bcd7dadff88697f320ff1fa41dc8e63
Reviewed-Content-Hash: design/art/art-bible.md e734cf3ce413dccc634b43ca0dfd2c76df0bce19
