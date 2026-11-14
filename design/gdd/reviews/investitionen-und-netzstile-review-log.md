# Review-Log: Investitionen und Netzstile

## Review — 2026-11-14 — Verdict: NEEDS REVISION
Review mode: lean · Workflow: standard
Scope signal: L
Specialists: keine (Lean-Modus)
Blocking items: 3 | Recommended: 12
Summary: Das GDD ist in sich stimmig; Registry-Werte und fast alle Rechenbeispiele der ACs (quelle, region_preis, Stilmaß, Betriebskosten, Kontrollverlauf) sind nachgerechnet und stimmen. Zwei Blocker liegen in den Nachzügen der Geschwister-GDDs (alte Kommandoregistrierungen, Bereich von `kais_max`), einer in AC-12. Die alten Kommandonamen in Prognose sind bekannt und nicht als Blocker gewertet.
Prior verdict resolved: First review
Findings:
- [BLOCKING] Dependencies (Nachzüge): Die Nachzüge sind unvollständig. Liniennetz AC-6, Schiffe AC-7 und AC-12 sowie Engpass AC-28 führen `linie_anlegen`, `schiff_anlegen` und `kais_setzen` noch als registrierte Kommandos; Brennpunkte AC-7 und AC-9 nutzen `linie_anlegen` als Spielerkommando. Das widerspricht AC-6 und Regel 3 dieses GDD.
- [BLOCKING] Formulas (Wertebereiche): `kais_max` hat in Engpass den Bereich 1 bis 8 (Zeile 208), hier 2 bis 16 (AC-4 nimmt 11 an). Die Ladeprüfung `start_kais ≤ kais_max` steht nur noch in Engpass, obwohl `kais_max` jetzt diesem GDD gehört.
- [BLOCKING] Acceptance Criteria AC-12: Der Kauf in +43 200 soll angenommen werden, die Kasse steht dann aber bei 7 100 000 und ein K kostet 7 200 000. Das AC muss Gegenstand und Kasse nennen.
- [RECOMMENDED] Cross-References: Zeile 361 widerspricht sich (Regel 2 in Brennpunkte ist schon angepasst); Zeile 366 ist veraltet (der Index ist schon geändert).
- [RECOMMENDED] Core Rules Regel 2: Bei `kai_kaufen` steht `hafen_unbekannt` (Zielsystem) vor dem eigenen `kein_rueckbau`. Diese Ausnahme sollte im Text stehen.
- [RECOMMENDED] Core Rules Regel 3: Klarstellen, dass ein Kontrollverlauf ein Kommando schon in der Prüfung ablehnt und der Fehlerzähler dabei gleich bleibt (wie AC-33). Fehlerzähler +1 gilt nur im Hauptverlauf.
- [RECOMMENDED] Nachzug Wirtschaft: Edge Cases Zeile 296 begründet „der Kern rechnet dazwischen nicht“. Für KI-Kommandos gilt das nicht. An Regel 3 dieses GDD angleichen.
- [RECOMMENDED] Nachzug Engpass: Nach „kein Rückbau“ gibt es tote Pfade (Ende von Regel 6, Edge Case Zeile 278, zweiter Teil von AC-9 und AC-14). Dort vermerken, dass nur Tests sie erreichen.
- [RECOMMENDED] Nachzug Liniennetz: UI Zeile 351, Edge Case Zeile 247 und Zeile 403 nennen `linie_anlegen` noch als Kommando.
- [RECOMMENDED] Formulas Regionspreis: Entfernt eine Regeldaten-Version die Heimatregion, wird n = 0, und `region_preis(0)` ist nicht definiert.
- [RECOMMENDED] Formulas Wertebereiche: In der Kai-Kreuzprüfung festlegen, welcher `start_kais` gilt, wenn Häfen verschiedene Werte haben (der kleinste).
- [RECOMMENDED] Kopfzeile und Detailed Design: Kopfzeile „In Design“ gegenüber Index „Designed“; Zeile 23 und Zeile 108 widersprechen sich, ob Fachagenten befragt wurden.
- [RECOMMENDED] Overview: In der Liste der Kaufkommandos fehlen Linien.
- [RECOMMENDED] Acceptance Criteria AC-34: „zweimal headless“, es werden aber drei Läufe genannt.
- [RECOMMENDED] Player Fantasy, Tuning Knobs: Beide Abschnitte fehlen (bei standard nur ein Hinweis). Für die Startwerte fehlen sichere Bereiche, bezogen auf ihre Wirkung im Spiel.
- [NICE-TO-HAVE] AC-14: Sagen, dass „Region 2 erschlossen“ über einen Seam gesetzt wird, sonst stünden 6 000 000 mit in der Kaufzeile.
Reviewed-Content-Hash: design/gdd/investitionen-und-netzstile.md 2f3f133215c2d1cf436700a6b85da7605fb676c5
Reviewed-Content-Hash: design/registry/entities.yaml cf85188c55de058ff0c9bdf60758e2a3f5c04053
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md a63d8fba9b7142eeb43791f061e2e1533c429b43
Reviewed-Content-Hash: design/gdd/simulationskern.md 66f8e04c29a604619f899e1e24ac798214f7fa65
Reviewed-Content-Hash: design/gdd/weltdaten.md d79f3c32c4d987d84101309da60f385d3c3e2176
Reviewed-Content-Hash: design/gdd/wirtschaft-und-abrechnung.md 1112f46edaf959e2d56a2ae6900661ac15768a91
Reviewed-Content-Hash: design/gdd/schiffe-und-reisen.md 4e3802b90d7e1acac4586f565394ae06a1969870
Reviewed-Content-Hash: design/gdd/liniennetz-und-takt.md 39d5a1fd037c1dd2b2084d58baab72b4c84d9a0e
Reviewed-Content-Hash: design/gdd/engpass-und-grundsaetze.md 6df7c06b816b7bcef044cc4014260c6cae987510
Reviewed-Content-Hash: design/gdd/brennpunkte-und-massnahmen.md 7b8e5fb74350da12461aa46ee4e50737409a2acd
Reviewed-Content-Hash: design/gdd/nachweis.md 47e86300618f9964c1fa29a6d3ad15e98e16bea3
Reviewed-Content-Hash: design/gdd/spielstand.md f497d8241df9e808c26c319af39aceac43bb72f1
Reviewed-Content-Hash: design/gdd/game-concept.md 0abbf5c38bcd7dadff88697f320ff1fa41dc8e63
Reviewed-Content-Hash: design/gdd/systems-index.md 224a11aae6fa5c6ad4be221f8927662294875d75

## Review — 2026-11-14 — Verdict: NEEDS REVISION
Review mode: lean · Workflow: standard
Scope signal: L
Specialists: keine (Lean-Modus)
Blocking items: 3 | Recommended: 10
Summary: Re-Review nach Commit ac40840. Die alten Blocker 2 (`kais_max` 2 bis 16, Ladeprüfung hier) und 3 (AC-12, nachgerechnet) sind behoben. Blocker 1 ist nur teilweise behoben: Beim Fix ging in Schiffe AC-12 eine Verneinung verloren, und Liniennetz AC-53, AC-54 sowie Engpass AC-32 nutzen noch `linie_anlegen` beziehungsweise `kais_setzen` als geloggte oder ausgeführte Kommandos. Alle Blocker sind mechanisch und liegen in Geschwister-GDDs; das GDD selbst ist stimmig, die Registry-Werte stimmen. Nach Nutzerregel folgt kein weiteres Re-Review.
Prior verdict resolved: teilweise (2 von 3 Blockern)
Findings:
- [BLOCKING] Nachzug Schiffe AC-12 (Zeile 556): „`schiffszahl_setzen` nimmt ein einzelnes Schiff, einen Zielhafen oder eine Abfahrt entgegen“ widerspricht Schiffe Regel 3; Verneinung beim Fix verloren („nimmt kein …“).
- [BLOCKING] Nachzug Liniennetz AC-53 und AC-54 (Zeilen 512, 513): geloggtes `linie_anlegen` gibt es nicht mehr; `linie_kaufen` nennen, in AC-53 auch keine Kaufzeile bei Ablehnung in der Wiedergabe.
- [BLOCKING] Nachzug Engpass AC-32 (Zeile 587): Fork „führt `kais_setzen` aus“; richtig `kai_kaufen` (ändert auch die Kasse des Forks).
- [RECOMMENDED] Core Rules Regel 2: Ausnahme `hafen_unbekannt` vor `kein_rueckbau` bei `kai_kaufen` im Text nennen (offen seit erstem Review).
- [RECOMMENDED] Core Rules Regel 3: Ablehnung im Kontrollverlauf schon in der Prüfung, ohne Fehlerzähler (offen).
- [RECOMMENDED] Nachzug Wirtschaft Edge Cases Zeile 296: Begründung gilt nicht für KI-Kommandos (offen).
- [RECOMMENDED] Nachzug Engpass: tote Pfade nach „kein Rückbau“ (Edge Case Zeile 278, AC-9, AC-14) als nur im Test erreichbar vermerken (offen).
- [RECOMMENDED] Nachzug Liniennetz: Edge Cases 242 und 247, UI Zeile 351, Zeile 403 nennen `linie_anlegen` wie ein Kommando (offen, erweitert).
- [RECOMMENDED] Nachzug Schiffe Zeile 437: `schiff_anlegen` unter „Kommandos“ (neu).
- [RECOMMENDED] Formulas Regionspreis: `region_preis(0)`, wenn eine Regeldaten-Version die Heimatregion entfernt (offen).
- [RECOMMENDED] Kopfzeile und Konsultationshinweise: „In Design“ gegenüber Index „Designed“; Zeile 23 und 211 gegen Zeile 108 (offen).
- [RECOMMENDED] Player Fantasy, Tuning Knobs: fehlen (bei standard nur Hinweis); sichere Bereiche der Startwerte fehlen (offen).
- [RECOMMENDED] Cross-References, Open Questions: Prognose nennt noch alte Kommandonamen (Zeilen 363, 531); wird dort angeglichen, kein Blocker.
- [NICE-TO-HAVE] AC-14: „Region 2 erschlossen“ über Seam setzen (offen).
Reviewed-Content-Hash: design/gdd/investitionen-und-netzstile.md 72af42408b98fc71ed13a37cebd77b99eee78ba6
Reviewed-Content-Hash: design/registry/entities.yaml 446813fdf46311ed0c3604f9169e2b520608ca70
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md a63d8fba9b7142eeb43791f061e2e1533c429b43
Reviewed-Content-Hash: design/gdd/liniennetz-und-takt.md a53200d8505e41276275c8b06657ad2023fcef86
Reviewed-Content-Hash: design/gdd/schiffe-und-reisen.md 43cb9a21c20072bcd525d912137879c972f68a79
Reviewed-Content-Hash: design/gdd/engpass-und-grundsaetze.md 12308222356a3324392ff663ff79b137c37c3997
Reviewed-Content-Hash: design/gdd/brennpunkte-und-massnahmen.md e789eab71473ac861e90dafdb4b18269913720de
Reviewed-Content-Hash: design/gdd/wirtschaft-und-abrechnung.md 1112f46edaf959e2d56a2ae6900661ac15768a91
Reviewed-Content-Hash: design/gdd/systems-index.md 3404bf6215e247af19083e827ed516815cb11721
