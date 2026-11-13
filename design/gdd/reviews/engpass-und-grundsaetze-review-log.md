# Review-Log: Engpass und Grundsätze

## Review — 2026-11-13 — Verdict: NEEDS REVISION
Review mode: lean · Workflow: standard
Scope signal: L
Specialists: keine (Lean-Modus)
Blocking items: 3 | Recommended: 9
Summary: Die Formeln und fast alle Akzeptanzkriterien sind nachgerechnet und stimmen; die eigenen Regeln sind präzise und deterministisch umsetzbar. Blockierend sind der fehlende Nachzug in vier anderen GDDs, die das GDD selbst vor diesem Review verlangt, und die fehlende Zuordnung, welcher Grundsatz welchen Engpass-Grund löst: Die Wahlen im Fach Am Kai ändern nur die Reihenfolge und beenden einen Kai-Engpass nie, obwohl Game Feel und Hafen-Panel das versprechen. Dazu kommt ein Wertkonflikt mit Fracht und Nachfrage bei der Zahlenanzeige der Frachtpunkte. Ein Senior-Verdikt des creative-director wurde im Lean-Modus nicht eingeholt.
Prior verdict resolved: First review
Findings:
- [BLOCKING] Dependencies, Cross-References, Open Questions: Der Nachzug in Fracht und Nachfrage (Regel 9, Abhängigkeit weich statt hart), Schiffe und Reisen (`kai_zugewiesen`, Antwortwerte, Lade-Schnittstelle), Liniennetz und Takt („Lage, `frei_ab`“) und Simulationskern Regel 16 (Kaikapazität als Stammobjekt) fehlt; `kai_zugewiesen` und `lade_regeln` existieren nur auf dieser Seite. Die Abhilfe liegt in den vier anderen GDDs.
- [BLOCKING] Overview, Game Feel, UI Requirements: Keine Zuordnung von Grundsätzen zu Engpass-Gründen. Am-Kai-Wahlen ändern nur die Reihenfolge und leeren die Warteschlange nicht früher; bei Dauerstau macht die Alterssicherung die Zuweisung zur reinen Ankunftsfolge. Nur `kurz_laden`, Kais oder Maßnahmen lösen einen Kai-Engpass, kein Grundsatz einen Umstieg-Engpass. Game Feel („Der Stau löst sich über die nächsten Liegezeiten“) und der Knopf „Grundsätze ändern“ im Kai-Abschnitt versprechen anderes.
- [BLOCKING] Visual/Audio, Tabelle „Marke und Grund“ (Zeile 343): „5 Punkte oder Zahl ab 600“ widerspricht Fracht und Nachfrage („Zahl ab 720“); bei 600 TEU zeigt der Hafen 5 Punkte, die Zahl erst ab 720.
- [RECOMMENDED] Formulas `kais_max`, AC-8: Der „schlimmste MVP-Knoten“ ist als Wendehafen gerechnet (48 Anläufe); als Zwischenhafen sind es 96 Anläufe, 3333 ‰ bei 1 Kai und 833 ‰ bei 4 Kais, nicht unter 500 ‰.
- [RECOMMENDED] Overview: Bei Stau heißt dort „die Rückfallregel, die auf ein stabiles Niveau bremst“; laut Regeln bremst die feste Umsteige-Bremse. Konzept Säule 4 („gesteuert von Rückfallregeln des Spielers“) angleichen.
- [RECOMMENDED] Formulas `schwere_pm`: Der Bereich „im MVP etwa 1000 bis 2000“ für `schwere_umstieg` ist nicht hergeleitet; die Schranke aus Regel 11 erlaubt mehr.
- [RECOMMENDED] Edge Cases, Regel 6: Neue Regeldaten senken `kais_max` unter gespeicherte `kais`; AC-28 setzt den Fall voraus, ungeregelt.
- [RECOMMENDED] Acceptance Criteria AC-19: Bedingung t < T + 21600 fehlt, sonst greift die Alterssicherung.
- [RECOMMENDED] Formulas `umstieg_grenze_teu`, `kurz_teu`: `kapazitaet_max` und `kapazitaet_min` sind kein Feld der Weltdaten; als berechnet kennzeichnen, `kapazitaet_min` definieren.
- [RECOMMENDED] Game Feel, AC-40: „Gilt ab der nächsten Zuweisung.“ passt nicht zu Beim Laden und Bei Stau (dort ab dem nächsten Ladevorgang).
- [RECOMMENDED] Formulas `stau_dauer_s`: Ein Wert steuert Engpass-Schwelle und Alterssicherung; Kopplung nennen oder trennen.
- [RECOMMENDED] Acceptance Criteria AC-38: „erkennbar“ ist nicht messbar; Kontrast-Grenzwert angeben.
- [NICE-TO-HAVE] Formulas `kurz_teu`: Küstenfrachter etwa +16 %, nicht +14 %; gleichzeitige Ankunft an freiem Kai umgeht den Grundsatz (Edge Case); gespeicherte Kai-Abweichung gleich neuem `start_kais` löschen.
Reviewed-Content-Hash: design/gdd/engpass-und-grundsaetze.md 0a92def49185e75be0f169c8583b4195f28e902d
Reviewed-Content-Hash: design/registry/entities.yaml 622840f18bd4d76cd0dce4b68b9e491e1a9325c4
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md a63d8fba9b7142eeb43791f061e2e1533c429b43
Reviewed-Content-Hash: design/gdd/simulationskern.md f38cd93b294edfef2a97bb58f8d52fd2561ac505
Reviewed-Content-Hash: design/gdd/weltdaten.md 701795a486bd8814b83d4d20f8528d047e537b38
Reviewed-Content-Hash: design/gdd/liniennetz-und-takt.md 2e92f3ff36998270ea450b3ef8da8192f1d8ee9b
Reviewed-Content-Hash: design/gdd/fracht-und-nachfrage.md a8722617e0c83afd2a9c47eb802bbc0d9200a25f
Reviewed-Content-Hash: design/gdd/schiffe-und-reisen.md c94dcafeb644cc7762beeb7f599713e377d98349
Reviewed-Content-Hash: design/gdd/game-concept.md 98d0284e299bc6f2b405dd07c9215d154bf7f965

## Review — 2026-11-13 — Verdict: NEEDS REVISION
Review mode: lean · Workflow: standard
Scope signal: L
Specialists: keine (Lean-Modus)
Blocking items: 1 | Recommended: 4
Summary: Re-Review. Blocker 1 (Nachzug in Fracht und Nachfrage, Schiffe und Reisen, Liniennetz und Takt und Kern Regel 16) und Blocker 3 (Zahl ab 720) sind behoben; die Nachzüge passen zum Engpass-GDD, die Registry-Werte stimmen. Blocker 2 ist nur teilweise behoben: Die Tabelle nach Regel 13 ordnet die Gründe jetzt ehrlich zu, verspricht aber ohne Bedingung, dass `kurz_laden` einen Kai-Engpass löst; beim Küstenfrachter mit Planfüllung bringt die Regel 0 %, voll beladen +16 %, beim Hochseefrachter +22 % bis +43 %. Nach der Regel des Nutzers folgt kein weiterer Review-Lauf; der Restblocker wird direkt behoben. Ein Senior-Verdikt des creative-director wurde im Lean-Modus nicht eingeholt.
Prior verdict resolved: Teilweise (Blocker 1 und 3 behoben, Blocker 2 teilweise)
Findings:
- [BLOCKING] Detailed Design Regel 13 (Tabelle), Overview, Game Feel, UI Requirements („Hilft hier“): `kurz_laden` steht ohne Bedingung unter „Löst ihn“. Der Gewinn liegt bei 0 % (Küstenfrachter, Planfüllung) bis +43 % (Hochseefrachter, voll). Abhilfe: unter „Mildert“ einordnen oder die Bedingung nennen und „Kurz laden“ nur anbieten, wo der Gewinn die Überlast deckt.
- [RECOMMENDED] Dependencies (Zeilen 317, 319 bis 321), Cross-References (Zeilen 469, 471 bis 473), Testvoraussetzungen (Zeile 493): Nachzug noch als offen vermerkt, obwohl Zeile 465 und 617 ihn als erledigt melden.
- [RECOMMENDED] Hinweis an Schiffe und Reisen Regel 9: „weist es einen Kai zu, ruft es …“ lässt offen, wer `kai_zugewiesen` ruft (gemeint: Engpass).
- [RECOMMENDED] Konzept Säule 4: „gesteuert von Rückfallregeln des Spielers“ noch nicht an die feste Umsteige-Bremse angeglichen (Overview ist angepasst).
- [RECOMMENDED] Aus dem ersten Review weiter offen: `kais_max` und AC-8 (48 statt 96 Anläufe), Herleitung `schwere_umstieg`, Senkung von `kais_max` unter gespeicherte `kais`, AC-19 (t < T + 21600), `kapazitaet_max`/`kapazitaet_min` als berechnet kennzeichnen, „Gilt ab der nächsten Zuweisung“ (Zeile 397, AC-40), AC-38 messbar machen. Erledigt: Kopplung von `stau_dauer_s` genannt.
- [NICE-TO-HAVE] Visual/Audio Zeile 350 „5 Punkte oder Zahl“ ist bei 600 TEU ungenau; Zeile 195 „+14 %“ statt +16 %.
Reviewed-Content-Hash: design/gdd/engpass-und-grundsaetze.md 284e9f19acbbce9fdd25cbc57cca793a1dfe4ef5
Reviewed-Content-Hash: design/registry/entities.yaml 622840f18bd4d76cd0dce4b68b9e491e1a9325c4
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md a63d8fba9b7142eeb43791f061e2e1533c429b43
Reviewed-Content-Hash: design/gdd/simulationskern.md d573a81c06ecf69266b97c6ad5a5c69c9ca4b3e3
Reviewed-Content-Hash: design/gdd/liniennetz-und-takt.md 147ef4179997dca04be2453ca1d74d744b72c19e
Reviewed-Content-Hash: design/gdd/fracht-und-nachfrage.md d97c883cca136ca718b3a1bd897a9f40668eb619
Reviewed-Content-Hash: design/gdd/schiffe-und-reisen.md 90a47a71bb222757ff65ae3306e4746ca1950205
Reviewed-Content-Hash: design/gdd/game-concept.md 98d0284e299bc6f2b405dd07c9215d154bf7f965
