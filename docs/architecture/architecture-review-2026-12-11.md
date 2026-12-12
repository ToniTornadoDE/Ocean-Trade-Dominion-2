# Architektur-Review 2026-12-11

> Vierter Lauf von `/architecture-review` (Modus full). Anlass sind die Commits 0099d349 („close open ADR points before acceptance“) und 86b12129 („carry ADR additions into GDDs“). Sie schließen die offenen Punkte aus dem Review vom 2026-12-10 und führen dafür neue Schnittstellen ein. Dieser Lauf prüft diese Schnittstellen gezielt gegeneinander, über alle acht ADRs, `architecture.md` und die betroffenen GDDs. Er ändert keine ADR, keine GDD und nicht `architecture.md`; Befunde dazu stehen nur hier. Er setzt keinen Status.

Mode: full
Workflow: standard
Workflow-Overrides: Simulationskern, Prognose und Nachweis auf full
Engine: Godot 4.7.2 (GDScript, Web-Export, Compatibility, `thread_support=false`)
Stand: Commit 86b12129
GDDs Reviewed: 20 Approved-MVP-GDDs; direkt gelesen wurden die Änderungen aus 86b12129 in Einstieg, Entscheidungs-Oberfläche, Simulationskern, Spielstand und Zeitraffer, dazu gezielt Prognose Regeln 2 und 10, Test-Messung Edge Case „neue Welt“ und AC-18, Spielstand Regel 1, Edge Cases und UI Requirements, Einstieg Regel 2 (L4 bis L10)
ADRs Reviewed: 8 (ADR-0001 bis ADR-0008, alle Proposed); die Änderungen aus 0099d349 und 86b12129 vollständig, die übrigen Abschnitte nach Bedarf

Freshness check gegen den Bericht vom 2026-12-10 (Mode full, Workflow standard, deckt diesen Lauf also ab): alle acht ADRs, fünf GDDs (Einstieg, Entscheidungs-Oberfläche, Simulationskern, Spielstand, Zeitraffer) und `architecture.md` sind CHANGED. Weil `architecture.md` geändert ist, läuft die Review vollständig. Kein `UNRESOLVED`, kein `GONE`. `docs/consistency-failures.md` existiert nicht und ist nicht gestempelt.

Receipts (Inhaltshashes zum Zeitpunkt des Lesens; die Registry nach ihrer Aktualisierung in diesem Lauf):

Reviewed-Content-Hash: docs/architecture/adr-0001-simulationskern.md 8eb0bc076049fb8f96ec03365818b217048ffee0
Reviewed-Content-Hash: docs/architecture/adr-0002-spielstand-und-speicher-port.md 5625a61f344509b62b620631b717c6386eabcde5
Reviewed-Content-Hash: docs/architecture/adr-0003-host-hauptschleife-web-plattform.md e0e40804e86d0a79857c06f2450bca1d5c8d1906
Reviewed-Content-Hash: docs/architecture/adr-0004-regeldaten-weltdaten-datenformat.md 54ec72433888afacd8de6b3b2cbaa1b6497b559a
Reviewed-Content-Hash: docs/architecture/adr-0005-fachsystem-modulvertrag.md f90fe5b9e31bdd7b07619561d7caed9ae4730362
Reviewed-Content-Hash: docs/architecture/adr-0006-prognose-nachweis-pipeline.md b0bf92fa59d0f7b1ec49b61b0d4aef21f3a55c71
Reviewed-Content-Hash: docs/architecture/adr-0007-darstellung-lesesichten-ereignisstrom.md 1180049757e2dbf28a167cd3bea5117ee55976b0
Reviewed-Content-Hash: docs/architecture/adr-0008-test-und-messinfrastruktur.md ab021b5911085635e0c20680e4470ab98d15b402
Reviewed-Content-Hash: design/gdd/brennpunkte-und-massnahmen.md cd767c6efcd07575e2e92b0c8b986e25c2d09534
Reviewed-Content-Hash: design/gdd/einstieg.md c06e68d51315cb62060b9cc3159bda1c9ea149e4
Reviewed-Content-Hash: design/gdd/engpass-und-grundsaetze.md 2361301c9b26ab897815d88d0aa69f90966d238b
Reviewed-Content-Hash: design/gdd/entscheidungs-oberflaeche.md 296bf86d60d307af7f904b403e1c78048ef79962
Reviewed-Content-Hash: design/gdd/ereignisse.md 55f57091d9de6255add5ebd25c6919db3231f282
Reviewed-Content-Hash: design/gdd/fracht-und-nachfrage.md 46fcebb173c39902f0b517739c914f06afeb792d
Reviewed-Content-Hash: design/gdd/game-concept.md 521ba33e6053b01e8f88916385bb1698873b1b49
Reviewed-Content-Hash: design/gdd/gdd-cross-review-2026-11-21.md 8d285f31108a32e1949a18ababfa6df70f00b0ff
Reviewed-Content-Hash: design/gdd/investitionen-und-netzstile.md 34bedc6530b0800eb0499703dc51160631021e7f
Reviewed-Content-Hash: design/gdd/karte-und-netzdarstellung.md ebc737b5efebefe1668c9e55e21c97789e9576b6
Reviewed-Content-Hash: design/gdd/ki-reederei.md 29fc9d48b47c55657a69abedb7dcc6e306ed2a2a
Reviewed-Content-Hash: design/gdd/liniennetz-und-takt.md 53414e342be90ac6b0b4f21f4bb623e51e067399
Reviewed-Content-Hash: design/gdd/nachweis.md d537bb25e9629c8d2fb2fe07d592e560105de562
Reviewed-Content-Hash: design/gdd/prognose.md 001ea83f92ceb3de45c363bfe91f5e792e3b8b57
Reviewed-Content-Hash: design/gdd/reederei-identitaet.md 717daf52db8394529f1d7aa2bbc33778f6145127
Reviewed-Content-Hash: design/gdd/schiffe-und-reisen.md 7efe32c9204392f1f67392d8d6010b973778ed67
Reviewed-Content-Hash: design/gdd/simulationskern.md 3d3ae872b9acd57d904499f8054c0f7e9aa43e7d
Reviewed-Content-Hash: design/gdd/spielstand.md 88e936bbba4520dc79bdaf802a7490c98b6a276a
Reviewed-Content-Hash: design/gdd/systems-index.md 2cbafbca24bdddc09eb909d3dd3f6ada480cc1de
Reviewed-Content-Hash: design/gdd/test-messung.md 3871dba78946eb869d6859fb7630a87f36c657be
Reviewed-Content-Hash: design/gdd/weltdaten.md d8015b1fa331dc67452ea4367bfff523272430af
Reviewed-Content-Hash: design/gdd/wirtschaft-und-abrechnung.md 54af76a9830ae5dea1716235a74419236844d89b
Reviewed-Content-Hash: design/gdd/zeitraffer-rueckkehr-logbuch.md 62214a662d1bf1edeabb1e8e855d865163cd8358
Reviewed-Content-Hash: docs/architecture/tr-registry.yaml e88a78c68a546105572b6d3509406340ffd44802
Reviewed-Content-Hash: docs/architecture/architecture.md 236f3970674034661f005a4b1521384a91ef1f9f
Reviewed-Content-Hash: docs/engine-reference/godot/breaking-changes.md c01fad937ab444eeb872a94549355eeb4f4ee216
Reviewed-Content-Hash: docs/engine-reference/godot/current-best-practices.md f8813a42751708fc57825b3c48db1af3c215ec8f
Reviewed-Content-Hash: docs/engine-reference/godot/deprecated-apis.md 6a1353983e1db0d7bc0cc41a568b039495b5413c
Reviewed-Content-Hash: docs/engine-reference/godot/VERSION.md 71b1b7cf1517741e1d7b7d6b768ca70cbd197a0e
Reviewed-Content-Hash: docs/engine-reference/godot/modules/animation.md ee51f50a46f8c63b771f62fe438947d4d84c59e3
Reviewed-Content-Hash: docs/engine-reference/godot/modules/audio.md c72af247505908a04f84a1dd3e765939efe700bd
Reviewed-Content-Hash: docs/engine-reference/godot/modules/input.md 3406b1b813858898696e510ea0accfcc7df98af8
Reviewed-Content-Hash: docs/engine-reference/godot/modules/navigation.md 7ae18ffbd2c3230cb19d610373225bfba187a472
Reviewed-Content-Hash: docs/engine-reference/godot/modules/networking.md 6606880462a2241014f77feb9610c5611e659ec6
Reviewed-Content-Hash: docs/engine-reference/godot/modules/physics.md 3b6ac8947f3f3e8c9ac9e6e0ff6cac06fdb8d805
Reviewed-Content-Hash: docs/engine-reference/godot/modules/rendering.md 37e29e3eb4e0ca5aba4e8f3600800d0d183890f9
Reviewed-Content-Hash: docs/engine-reference/godot/modules/ui.md 30ad166ab8c4e92c15aa37ed3464483b92b7845b
Reviewed-Content-Hash: docs/engine-reference/godot/modules/web-export.md 10279cfdcf0bee9b5a29f2fa991aebd6d1a09be1
Reviewed-Content-Hash: project.yaml b77652d8d1adee998d64db4d633764d8ee383bde
Reviewed-Content-Hash: .claude/docs/technical-preferences.md 73e4b4d8464e83a21f4956963b2ac621e5f281aa
Reviewed-Content-Hash: .claude/skills/architecture-review/SKILL.md 8c1dd9d6f27f396e3b769b939de27d780d7c486a
Reviewed-Content-Hash: .claude/skills/architecture-review/references/1-load.md 9a65759ebdbb2cb1f9744775bfed18cb25e76347
Reviewed-Content-Hash: .claude/skills/architecture-review/references/2-extract-requirements.md d08ea0b0e9ab9760b0d8bfe0cd9115f0bc40f8e2
Reviewed-Content-Hash: .claude/skills/architecture-review/references/3-traceability.md bb7b6b65c5e5e5b8869fa692413aa831615dede7
Reviewed-Content-Hash: .claude/skills/architecture-review/references/4-conflicts.md 0d30f8173b23248a32523a365b606dd1ce9642ab
Reviewed-Content-Hash: .claude/skills/architecture-review/references/5-engine.md 9a0de3ccca214e473e9433450462e0c6e57f9de2
Reviewed-Content-Hash: .claude/skills/architecture-review/references/6-document-coverage.md dcce78482ec2ce60048989b6f9d1f797dd0a9a0e
Reviewed-Content-Hash: .claude/skills/architecture-review/references/7-report.md a43e17378df952791974dab5f10d7a98c16156fe
Reviewed-Content-Hash: .claude/skills/architecture-review/references/8-write.md bf6d8946fc7b9e19eda7f65503a5c8f593a0d2b1
Reviewed-Content-Hash: .claude/skills/architecture-review/references/9-handoff.md ade419da14b200ae3bc8d00ed3f2c04707a6275b
Reviewed-Content-Hash: .claude/skills/architecture-review/references/lens-engine.md d7770f2737d185cf51a338aaf550fa01b773fb07
Reviewed-Content-Hash: docs/architecture/tr-baseline-vorlaeufig.md 537622634f2d97dbc19c447f802bca9bfbf51628

---

## Verdikt: CONCERNS

Es gibt keinen Zyklus im deklarierten Abhängigkeitsgraphen, keine veraltete Engine-API und keine Anforderung ohne ADR. Die Ergänzungen vom 2026-12-11 schließen alle Punkte, die das Review vom 2026-12-10 vor Accepted verlangt hat. Das Verdikt bleibt CONCERNS, aus drei Gründen:

1. **Alle 242 aktiven Anforderungen ruhen auf Proposed-ADRs.** Das begrenzt das Verdikt auf CONCERNS, bis die Freigaben erfolgt sind.
2. **Ein Widerspruch zwischen ADRs (I1):** ADR-0003 setzt aus dem Feature-Tag `messbau` den Schalter `testbau`. Damit laufen im Messbau alle Testlasten und Seams mit, und die Messungen an Prüfpunkt A messen nicht das Spiel.
3. **Vier neue Schnittstellen haben eine Lücke, die Programmierer erfinden müssten (I2 bis I5):** Der Haken `fensterende_erreicht` hat kein Gegenstück im Modulvertrag; `messwerte_lesen` erwartet einen Typ, den es mitten in der Scheibe nicht gibt; die `EigenabschnittQuelle` erfährt die neue Welt nicht; der Lauf nach dem Bestätigen hat keine Anforderungsnummer. Fünf Anforderungen, die die Commits auf 🟡 gesetzt hatten, stehen deshalb wieder auf ⚠️.

Alle Blocker sind klein und mit je einem Absatz in der betroffenen ADR zu schließen. Kein Befund macht die Architektur unbaubar; deshalb nicht FAIL.

## Befunde nach Schwere

| ID | Schwere | Kurz | Stellen | Blockiert Accepted von |
|---|---|---|---|---|
| I1 | hoch | Messbau setzt `testbau`; Testlast und Seams verfälschen die Messungen | ADR-0003 Z.88; ADR-0007 Z.162; ADR-0005 Z.282, Z.455; ADR-0008 Z.152, Z.243, Z.325 | ADR-0003, ADR-0007, ADR-0008 |
| I2 | hoch | `fensterende_erreicht`: kein Gegenstück im Modulvertrag, keine Abfrage des nächsten `t_ende` | ADR-0001 Z.189; ADR-0006 Z.140, Z.221; ADR-0005 Z.220 und Key Interfaces | ADR-0006, ADR-0001 (ADR-0005, falls über einen Hook gelöst) |
| I3 | mittel | `messwerte_lesen(sichten: Snapshot, …)`: Typ nirgends definiert, Snapshot entsteht nur am Bildende | ADR-0006 Z.217 bis Z.219; ADR-0001 Z.204, Z.296; ADR-0007 Z.83; ADR-0005 Z.116 | ADR-0006 (ADR-0001 Z.296 im selben Zug) |
| I4 | hoch | `EigenabschnittQuelle` erfährt die neue Welt nicht; der zweite Platz schreibt alte Werte zurück | ADR-0002 Z.220, Z.223, Z.333 | ADR-0002 |
| I5 | mittel | Anforderungsnummer des Laufs nach dem Bestätigen undefiniert; unterdrücktes „Katalog neu lesen“ liefert eine Nummer ohne Lauf | ADR-0006 Z.108, Z.112 bis Z.114, Z.184; ADR-0005 Z.219 | ADR-0006 |
| I6 | mittel | Weg von `LadeErgebnis.eintraege_fehlen` (und aller Spielstand-Meldungen) zur Darstellung undefiniert | ADR-0002 Z.257, Z.293; ADR-0007 Z.92 | nein (vor `/create-epics` der Presentation-Schicht) |
| I7 | mittel | Typen aus späteren ADRs in ADR-0001 ohne deklarierte Abhängigkeit (faktischer Zyklus) | ADR-0001 Z.65, Z.276 bis Z.296; ADR-0002 Z.312 | nein, wenn alle in einer Runde freigegeben werden |
| I8 | mittel | Pfade `src/kern/prognose/`, `src/kern/nachweis/` gegen Module Ownership `src/systeme/<system>/` | ADR-0006 Z.177, Z.191, Z.203; `architecture.md` Z.81 | nein |
| E7 | mittel | `EigenabschnittQuelle extends RefCounted`; Einstieg und Zeitraffer sind Knoten | ADR-0002 Z.216, Z.321 | nein (Klarstellung im selben Zug wie I4 empfohlen) |
| K1 | mittel | Bekannte Lücke: Kommandoart in Journal und Log als Name oder Nummer | ADR-0002 Z.134, Z.162; ADR-0005 Z.152 | nein (vor der ersten Story des Spielstands entscheiden) |
| A1 | mittel | `architecture.md` widerspricht den neuen Schnittstellen in einer normativen Zeile | `architecture.md` Z.75, Z.78, Z.99 bis Z.105, Z.159, Z.183 | nein (vor `/create-control-manifest`) |
| I9 | niedrig | `welt_gruenden` und offene Prognose-Anforderungen; Reihenfolge von `lauf_verwerfen` in der Warteschlange | ADR-0001 Z.243; ADR-0006 Z.108, Z.111 | nein |
| I10 | niedrig | `welt_angelegt(&"nicht_verfuegbar")` „meldet sofort“: Signal vor Rückgabe der Auftrags-ID | ADR-0002 Z.235, Z.309 bis Z.310 | nein |
| I11 | niedrig | Zeitpunkt des Stromeintrags eines KI-Kommandos (Annahme in Phase 60 oder Wirkung in Phase 255) offen | ADR-0007 Z.115 bis Z.139; ADR-0005 Z.185 | nein |
| I12 | niedrig | Lesewege-Zeile Prognose nennt `kommando_angenommen` nicht, ADR-0006 stützt das Bestätigen darauf | ADR-0005 Z.219; ADR-0006 Z.112 | nein |
| E8 | niedrig | `@abstract` in einer Zeile mit `class_name` (ADR-0002), gegen ADR-0005 Z.392 und die Engine-Referenz | ADR-0002 Z.290, Z.321, Z.343 | nein (berichtigen im selben Zug wie I4) |
| E9 | niedrig | Engine-APIs ohne Beleg in der Engine-Referenz (`unverified`) | ADR-0001 Z.247; ADR-0003 Z.88, Z.97; ADR-0007 Z.161 | nein |
| E10 | niedrig | Kürzen des Journals: Schlüsselbereich muss die Text-Schlüssel ausschließen (W3C, nicht Engine) | ADR-0002 Z.107, Z.351 | nein |
| K2 | niedrig | Bekannte Lücke: Altmessdaten gehen bei „Neue Welt“ aus L4 bis L6 verloren | ADR-0002 Z.221 bis Z.223, Z.516; Test-Messung Z.206, AC-18 | nein |
| V8 bis V14 | Wortlaut | überholte Sätze nach den Entscheidungen vom 2026-12-11 | siehe Abschnitt „Abweichungen im Wortlaut“ | nein |

## Neue Befunde im Einzelnen

### I1 — Messbau und Testbau sind vermischt (Widerspruch ADR-0003 gegen ADR-0005 und ADR-0008)

> **Erledigt (2026-12-11):** eigener Schalter `messbau` (`KernEinstellungen.messbau`, `KarteSeams.messbau`), `testbau` im Messbau aus; nachgezogen in ADR-0003 §1, ADR-0005 Abschnitte 9 und 11, ADR-0007 §5, ADR-0008 §6 und §7. Status der ADRs unverändert Proposed.

- **Stand:** ADR-0003 §1 (Z.88) legt ein Messbau-Preset mit dem Feature-Tag `messbau` fest. Der Host liest `OS.has_feature("messbau")` und übergibt daraus den Schalter `testbau` an den Kern (`KernEinstellungen.testbau`) und an die Karte. ADR-0007 §5 (Z.162) übernimmt das für `KarteSeams.zeichnen_erzwingen`.
- **Was `testbau` sonst bewirkt:** In Testbauten läuft die Invariantenprüfung über Systemgrenzen nach jedem Ereignis und nach jedem Kommando (ADR-0005 Z.282; „verlangsamt Tests“, Z.455; ADR-0008 Z.325). Der Testbau prüft außerdem die Prüfsumme samt Zähler vor und nach jedem `kommando_pruefen` (ADR-0005 Z.156). Alle Seams sind wirksam (ADR-0008 Z.152, Z.243), darunter „Invariante gezielt verletzen“ und das Zufallsprotokoll.
- **Folge:** Der Messbau dient genau den Messungen an Prüfpunkt A und am Gerät: Ereigniskosten je Art (ADR-0008 §7), `ki_zug_us` (ADR-0005 Z.296), Schiffe AC-62 mit voller Prognose-Last (ADR-0007 §5) und die Dauerlast. Mit `testbau` misst er ein Spiel mit Testlast. Die Zahlen wären systematisch zu hoch, und ein Budget würde zu Unrecht verworfen oder Platzhalter zu klein gesetzt.
- **Zusätzlich:** Der Scan aus ADR-0008 §6 prüft, dass Seam-Methoden nur in Seam-Klassen genannt werden. ADR-0007 §5 nimmt „die Messbau-Steuerung“ aus; diese Ausnahme steht nicht in ADR-0008.
- **Vorschlag:** Zwei getrennte Schalter. `KernEinstellungen.testbau` bleibt für das Testgerüst und Testbauten. Neu ist `KernEinstellungen.messbau` (und derselbe Schalter für die Karte), den der Host aus dem Tag `messbau` setzt; im Messbau gilt `testbau = false`. Sonden (ADR-0008 §7) und `KarteSeams.zeichnen_erzwingen` hängen an `messbau`, Seams und Invariantenprüfung an `testbau`. Änderungen: ADR-0003 Z.88, ADR-0007 Z.162 und Key Interfaces, ADR-0008 §6 und §7 (beide Schalter, Ausnahme im Scan). Alternative: ADR-0008 §7 erklärt ausdrücklich, dass alle Messungen im Messbau mit Testlast laufen und um sie bereinigt werden; das ist schwerer zu prüfen und wird nicht empfohlen.

### I2 — Haken `fensterende_erreicht` ohne Gegenstück (ADR-0001, ADR-0005, ADR-0006)

> **Erledigt (2026-12-11):** Port `FensterGrenzePort` (`naechste_grenze_s() -> int`, `fensterende_erreicht(t_ende, sichten: LesesichtRegister)`), vom Nachweis implementiert, vom Host vor dem Laden mit `Kern.fenster_grenze_anmelden` angemeldet, auch für Form (b); ADR-0001 Entscheidung 3, ADR-0003 §2, ADR-0005 Abschnitt 7, ADR-0006 §3, `architecture.md`.

- **Stand:** ADR-0001 Entscheidung 3 (Z.189) und ADR-0006 §3 (Z.140) lassen die Ereignisschleife des Hauptverlaufs `fensterende_erreicht(t_ende)` „des Nachweises“ rufen, bevor sie ein Ereignis nach `t_ende` ausführt oder die Laufzeit über `t_ende` vorrückt. ADR-0005 §7 (Z.220) nennt den Aufruf in der Zeile Nachweis.
- **Lücke 1, Aufrufweg:** Die Schleife gehört dem Kern (Foundation). Der Nachweis ist ein Feature-Fachsystem (`architecture.md` Z.81). Der Modulvertrag kennt nur die Hooks `ereignis_behandeln`, `startzustand_anlegen`, `nach_laden_ableiten`, `nach_fork_ableiten` und `abschluss_nach_aufruf` (ADR-0005 Key Interfaces). Ein Hook oder Port für `fensterende_erreicht` fehlt. Ohne ihn müsste der Kern die konkrete Klasse des Nachweises kennen; das verbietet ADR-0005 §8 für Fachsysteme und widerspricht der Schichtung.
- **Lücke 2, Grenze:** Die Schleife muss vor jedem Ereignis wissen, ob ein offenes Fenster eine Grenze `t_ende` hat und welche die nächste ist. `t_ende` liegt in den Fensterdaten des Nachweises (`verwaltung`) und folgt aus `zuletzt_aktiv`/`zielzeit` oder `fenster_max_s` (ADR-0006 Z.143). Keine ADR nennt eine Abfrage, mit der der Kern diese Grenze liest, und keine sagt, wie oft sie gelesen wird (je Ereignis ist teuer).
- **Vorschlag:** Ein schmaler Port im Kern, etwa `FensterGrenzePort` mit `naechste_grenze_s() -> int` (−1 ohne offene Grenze) und `fensterende_erreicht(t_ende: int) -> void`, vom Nachweis implementiert und bei `modul_registrieren` angemeldet. Der Kern vergleicht nur eine gespeicherte Zahl je Ereignis und fragt neu, wenn der Nachweis eine Änderung meldet (neuer Eingriff, Öffnen, Grenze gesichert). Alternative: ein optionaler Hook mit leerem Standardrumpf in `Fachsystem`; dann braucht auch ADR-0005 eine Ergänzung. Form b (vor einem neuen Eingriff) sollte denselben Aufruf ausdrücklich nennen; heute steht dort nur „sichert der Kern vor dessen Wirkung“ (ADR-0006 Z.142).

### I3 — Parametertyp von `messwerte_lesen` (ADR-0006, ADR-0001, ADR-0005, ADR-0007)

> **Erledigt (2026-12-11):** `messwerte_lesen(sichten: LesesichtRegister, t_s: int)`; `LesesichtRegister` in ADR-0005 Abschnitt 3 und Key Interfaces festgelegt, je Verlauf eines (ADR-0001 Entscheidung 4); überholter Kommentar in ADR-0006 gestrichen.

- **Stand:** ADR-0006 Key Interfaces (Z.219): `messwerte_lesen(sichten: Snapshot, t_s: int) -> Messwerte`. ADR-0001 (Z.204, Z.296) übernimmt: Der Fork liefert über `lesesichten.snapshot()` den Typ `Snapshot`.
- **Widersprüche:**
  - Eine Klasse `Snapshot` ist in keiner ADR definiert (auch `LesesichtRegister` und `KernStatus` nicht).
  - Ein Snapshot entsteht nach ADR-0007 Z.83 und `architecture.md` Data Flow 1 einmal je Bild am Ende der Scheibe und nur bei geändertem Zustand, mit streng steigender `snapshot_id`. Der Haken aus I2 feuert mitten in der Scheibe. Ein Snapshot dort würde die `snapshot_id` erhöhen und die Oberfläche zu einer neuen Prüfung bewegen (EO prüft bei jeder neuen `snapshot_id`, ADR-0007 Z.89), oder er wäre veraltet.
  - Fachsysteme lesen im Kern über `LesesichtRegister` (ADR-0005 Key Interfaces, Hooks); Lesesichten dürfen je `snapshot_id` zwischengespeichert werden (ADR-0005 Z.116) und wären mitten in der Scheibe ungültig.
- **Vorschlag:** `messwerte_lesen(sichten: LesesichtRegister, t_s: int)`. Das Register liest den aktuellen Stand des Verlaufs ohne Snapshot-Zwischenspeicher; `KernFork` stellt ein eigenes Register bereit (ADR-0001 Z.204 und Z.296 entsprechend). `LesesichtRegister` in ADR-0005 Key Interfaces als Klasse festlegen. Den überholten Kommentar ADR-0006 Z.217 bis Z.218 („muss ADR-0001 ergänzen“) streichen.

### I4 — `EigenabschnittQuelle` und die neue Welt (ADR-0002 §15, §16)

> **Erledigt (2026-12-11):** ADR-0002 §15 und §16 Schritt 4: Nach `&"ok"` und `&"nicht_verfuegbar"` ruft der Spielstand `laden(wert)` jeder Quelle mit dem Wert aus `neue_welt_wert()`, unmittelbar vor dem Signal `welt_angelegt`; `neue_welt_wert()` ändert keinen Zustand. E7 und E8 nicht bearbeitet.

- **Stand:** Beim ersten Platz der neuen Welt zieht der Spielstand die Werte über `neue_welt_wert()` (Z.223). Jeder weitere Platz zieht `wert_lesen()` (Z.220). `laden(wert)` ruft der Spielstand nur nach gelungenem Laden (Z.221, Z.335). Dass `migrieren` und `leer` keinen Zustand der Quelle ändern, steht ausdrücklich da; für `neue_welt_wert` steht nichts.
- **Folge:** Nach der Gründung behält die Quelle ihren alten Speicher. Zeitraffer liefert im zweiten Platz die alten `logbuch`-Zeilen zurück (gegen Zeitraffer Regel 18, „bei einer neuen Welt beginnt `logbuch` leer“), und die Anzeige zeigt sie bis dahin. Die Test-Messung verliert den Weltwechsel im zweiten Platz und hängt den Besuchssatz der neuen Welt an den Stand ohne Weltwechsel (gegen Test-Messung Edge Case Z.206 und AC-18). Bei `&"nicht_verfuegbar"` (L10) wird kein Platz geschrieben, die Anzeige bleibt aber ebenso auf dem alten Stand.
- **Vorschlag:** Ein Satz in §15 und §16: Nach `welt_angelegt(&"ok")` und nach `&"nicht_verfuegbar"` ruft der Spielstand `laden(wert)` jeder Quelle mit genau dem Wert, den er für den ersten Platz über `neue_welt_wert()` gezogen hat (bei `nicht_verfuegbar` ohne Platz). Bei `&"gescheitert"` und `&"woanders_geoeffnet"` erhält keine Quelle einen Wert. `neue_welt_wert()` ändert wie `migrieren` und `leer` keinen Zustand der Quelle. Matrix: TR-zeitraffer-007 und TR-messung-004 stehen bis dahin auf ⚠️.

### I5 — Anforderungsnummer des Laufs nach dem Bestätigen (ADR-0006 §2, ADR-0005 §7)

> **Erledigt (2026-12-11):** ADR-0006 §2 „Anforderungsnummer“: ein Zähler; der selbst gestartete Lauf erhält eine eigene Nummer, eine unterdrückte Anforderung gibt die Nummer dieses Laufs zurück; die Oberfläche wertet eine Nummer ≥ ihrer letzten als aktuell; ADR-0005 Abschnitt 7 angeglichen.

- **Stand:** `lauf_anfordern` liefert eine streng steigende Anforderungsnummer (Z.108, Z.184). Die Lesesicht der Prognose meldet „die Anforderungsnummer, zu der der Lauf gehört“ (Z.114); ADR-0005 Z.219 präzisiert „die `PrognosePort.lauf_anfordern` zurückgegeben hat“.
- **Lücke:** Den Lauf nach dem Bestätigen startet die Prognose selbst (Z.112); er hat keine Nummer aus dem Port. Der Sonderfall aus EO Regel 15 (Z.113) unterdrückt ein „Katalog neu lesen“ mit gleicher Liste; der Port hat dafür aber schon eine Nummer zurückgegeben, zu der nie ein Lauf gehört. Vergleicht die Oberfläche die Nummer der Lesesicht mit ihrer letzten Anforderung, zeigt sie dauerhaft „wird gerechnet“ oder verwirft gültige Ergebnisse.
- **Vorschlag:** Festlegen, dass eine unterdrückte Anforderung die Nummer des Laufs zurückgibt, den sie bestätigt (statt einer neuen), und dass der selbst gestartete Lauf eine eigene Nummer aus derselben Folge erhält, die die Lesesicht meldet. Alternativ: Die Oberfläche nutzt die Nummer nicht zum Vergleich, sondern nur Kandidatenliste und Laufzustand; dann die Nummer aus ADR-0005 Z.219 und ADR-0006 Z.114 streichen. Matrix: TR-oberflaeche-005 bis dahin ⚠️.

### I6 — Weg der Spielstand-Meldungen zur Darstellung (ADR-0002, ADR-0007)

ADR-0002 §18 (Z.257) sagt: „Der Spielstand zeigt die Meldung nach dem Laden.“ Der Spielstand hat keine Knoten. `LadeErgebnis` geht über das Signal `geladen` an den Kern (Z.293). ADR-0007 Z.92 verweist für Meldungen des Spielstands („nicht gesichert“ als Band) auf „die Lesesicht des Spielstands“; diese Lesesicht definiert keine ADR. Das betrifft nicht nur `eintraege_fehlen`, sondern alle Bänder und Sheets der Spielstand-Tabelle (Spielstand UI Requirements). Vorschlag: In ADR-0002 eine Lesesicht `SpielstandStatus` (Band nach Vorrang, offene Meldung wie „Einträge fehlen“, Stand-Zeile) festlegen und in ADR-0007 als Leseweg der Darstellung nennen, oder `eintraege_fehlen` und die Bänder über `kern_status()` führen. Nicht blockierend, weil die Darstellung erst mit `/create-epics` der Presentation-Schicht gebaut wird; Termin dorthin legen.

### I7 — Nicht deklarierte Abhängigkeiten (ADR-0001)

ADR-0001 steht auf „Depends On: None“ (Z.65). Seine Key Interfaces nutzen jetzt aber `HausfarbenLeser` (definiert in ADR-0004, `src/welt/`), `HaltMarke` und `PrognosePort` (Signaturen in ADR-0006) sowie `LadeErgebnis`, das ADR-0002 Z.312 „vom Kern definiert“ nennt, aber nur selbst festlegt. Würden die Kanten deklariert, entstünden die Zyklen ADR-0001 ↔ ADR-0004 und ADR-0001 ↔ ADR-0006. Das Skript meldet keinen `CYCLE`, weil die Kanten fehlen; das ist eine Beobachtung, kein Skriptbefund. Folge: Wird ADR-0001 allein freigegeben, nennt eine Accepted-ADR Typen aus Proposed-ADRs. Vorschlag: Die Typen dort festlegen, wo der Kern sie besitzt (`HaltMarke`, `PrognosePort`-Signatur und `LadeErgebnis` in ADR-0001; `HausfarbenLeser` als schmale `@abstract`-Schnittstelle in ADR-0001, implementiert in ADR-0004), oder alle acht ADRs in einer Runde freigeben, wie das letzte Review vorschlug. Nicht blockierend bei gemeinsamer Freigabe.

### I8 — Pfade von Prognose und Nachweis

ADR-0006 legt `PrognosePort`, `HaltMarke` und `Messwerte` unter `src/kern/prognose/` und `src/kern/nachweis/` ab (Z.177, Z.191, Z.203). `architecture.md` Z.81 führt Prognose und Nachweis als Feature-Fachsysteme unter `src/systeme/<system>/`, Ports unter `src/kern/ports/` (Z.159 bis Z.176). Vorschlag: `PrognosePort` nach `src/kern/ports/`, `HaltMarke` nach `src/kern/` (Fork-API), `Messwerte` nach `src/systeme/nachweis/`. Wortlaut, nicht blockierend.

### I9 bis I12 — kleinere Lücken

- **I9:** `welt_gruenden` verwirft „die alte Welt samt Prognose“ (ADR-0001 Z.243), nennt aber die Warteschlange des `PrognosePort` nicht. Der Host ruft `welt_gruenden` vor `bild()`, und `bild()` arbeitet die Warteschlange zuerst ab (ADR-0006 Z.108); eine Anforderung aus der alten Welt ginge nach Wartet und startete nach Live mit alten Kandidaten. Vorschlag: `welt_gruenden` leert die Warteschlange. Ebenso offen: ob `lauf_verwerfen` sofort wirkt oder in derselben Warteschlange in Aufrufreihenfolge (Z.111). Empfohlen ist die Warteschlange, sonst startet ein vor dem Schließen angeforderter Lauf nach dem Schließen.
- **I10:** Bei `&"nicht_verfuegbar"` „meldet [der Spielstand] sofort“ (ADR-0002 Z.235). Ein Godot-Signal ruft verbundene Methoden synchron, also vor der Rückgabe der Auftrags-ID aus `welt_anlegen`; der Kern kennt die ID dann noch nicht. Vorschlag: Meldung verzögert (`call_deferred` bzw. im nächsten Bild) oder `welt_anlegen` liefert in diesem Fall einen eigenen Rückgabewert. Gleiches gilt für den Rückgabewert von `Kern.welt_gruenden` bei Erfolg, den nur die Fehlerseite (−1) festlegt (ADR-0001 Z.282); ADR-0001 Z.243 nennt als Grund für −1 nur „läuft“, Z.281 auch „gescheitert“.
- **I11:** ADR-0007 §3 legt nicht fest, ob der Stromeintrag eines KI-Kommandos bei der Annahme im `ki_zug` (Phase 60) oder bei der Wirkung (Phase 255) entsteht (ADR-0005 Z.185). Wert 2 von `linie_kaufen` (die `quelle` der neuen Linie) gibt es erst mit der Wirkung. Vorschlag: „bei der Wirkung in Phase 255“.
- **I12:** Die Lesewege-Zeile Prognose (ADR-0005 Z.219) nennt die Meldung `kommando_angenommen` nicht; ADR-0006 Z.112 stützt den Abschluss beim Bestätigen darauf. Die Zeile Nachweis nennt sie. Ergänzen.

## Geprüfte Schnittstellen ohne Befund

- **`PrognosePort`:** Signatur in ADR-0001 Z.302 und ADR-0006 Z.185 gleich (`lauf_anfordern(quelle, kandidaten, anlass) -> int`, `lauf_verwerfen(anlass)`). Quellen `brennpunkt`, `grundsaetze`, `linie`, `nach_schiffskauf` passen zu Prognose Regel 2 (vier Orte). Nur die Oberfläche hält den Port (ADR-0001 Z.127, ADR-0006 Implementation Guidelines, ADR-0007 Implementation Guidelines). Der Zeitpunkt (Beginn des nächsten `bild()`, vor der Hauptverlaufs-Scheibe) ist deterministisch begründet. Der Sonderfall nach dem Bestätigen steht gleichlautend in EO Regel 15 und ADR-0006 Z.113.
- **Gründung:** `gruendung_bestaetigen(name: String, hausfarbe: StringName, heimathafen: int) -> bool` ist in ADR-0003 Key Interfaces und ADR-0007 Key Interfaces gleich; `Gruendung` (ADR-0001 Z.284 bis Z.288) trägt dieselben Felder plus `welt_seed`. Die Zustände passen zusammen: Kern in Laden mit Grund `gruendung`, Spielerkommandos mit `nicht_live` abgelehnt, nach `ok` über Nachholen mit 0 Scheiben nach Live, nach `nicht_verfuegbar` nach Live mit `nicht_gesichert`, nach `gescheitert` bis zum Neuladen in Laden (ADR-0001 Entscheidung 7, ADR-0002 §16, Simulationskern States, Einstieg Regel 4, Spielstand Edge Case „neue Welt angelegt“). Die Sicherungsnummern plus 1 und plus 2 schließen das stille Zurückkommen der alten Welt aus. Der Welt-Seed vom Host steht jetzt in Kern Regel 26 und Einstieg Regel 4 (neu: TR-kern-015).
- **`HausfarbenLeser`:** ADR-0004 §4, ADR-0001 (Konstruktor, Fork teilt die Referenz), ADR-0003 Z.95 (Host übergibt `Darstellung.hausfarben()`), ADR-0005 §7 (nur `identitaet`) und ADR-0007 (Darstellung liest nur `identitaet_lesen().hausfarbe_hex`, Rückfall Minze) stimmen überein. Der Hex-Wert geht nicht in Zustand oder Prüfsumme. Hinweis: Headless-Tests und der Golden-Run brauchen einen Fixture-Leser für den Konstruktor; ADR-0004 nennt ihn in der Validation, ADR-0008 noch nicht.
- **`HaltMarke`, `halt_setzen`, `am_halt`:** ADR-0001 Z.204 und Z.292 bis Z.294 gleich ADR-0006 Z.191 bis Z.200. Form b vergleicht mit dem Original-Log-Index; das ist richtig festgelegt.
- **Kommandonummern und Strombelegung:** Die zehn Kommandoarten aus ADR-0005 §4 haben je eine Nummer (Z.141 bis Z.150). 65 536 + 40 = 65 576 (`linie_kaufen`) und 65 536 + 43 = 65 579 (`region_erschliessen`) stimmen. Die Bereiche überschneiden sich nicht mit den Ereignisart-IDs 0 bis 65 535 (einschließlich `ART_PROGNOSE_SEED` 65 535). KI-Besitzer 2 bis 4 passt zu ADR-0005 Z.477. Kern Regel 24 ist nachgezogen.
- **Marke `ersetzen_offen`:** Schreiben im Beanspruchen des Ersetzens, Löschen in der Journal-Transaktion, Lesen und Löschen in jedem Beanspruchen, Merkmal nur bei L1 und gleicher Generation: in sich schlüssig und mit Spielstand Edge Cases, AC-32 und der neuen Meldungszeile vereinbar. Zum Schlüsselbereich siehe E10.
- **`KarteSeams.zeichnen_erzwingen`:** Signatur in ADR-0007 §5 und Key Interfaces gleich; Bauausschluss siehe I1.
- **`eigenabschnitt_anmelden`:** ADR-0002 Z.338 und ADR-0003 Z.96 gleich (vor `laden_starten`, `logbuch` nur im Web-Build).

## Bewertung der bekannten Lücken

- **K1 — Kommandoart in Journal und Log als Name oder Nummer.** *(Entschieden 2026-12-12: als Name; ADR-0002, ADR-0005 Abschnitt 4, Control Manifest.)* Gemeint sind Journal und Kommando-Log (Abschnitt `log`), nicht das Logbuch. ADR-0002 sagt nur „das Kommando als Wertbaum“ (Z.134) und „Kommandos … tragen das Format ihres Builds“ (Z.162). ADR-0005 Z.152 nennt die Lücke selbst. Bewertung: **mittel, blockiert Accepted nicht.** Die Wahl legt die Bytes von Journal, Log und Plätzen fest und damit Fixtures wie `platz_st.bin`; sie muss vor der ersten Story des Spielstands fallen. Empfohlen ist der Name als Text-Wert: Die Nummern sind Vorschlag und Klasse A, eine spätere Umnummerierung bliebe dann ohne Migration. Der Preis sind einige Bytes je Eintrag.
- **K2 — Altmessdaten bei „Neue Welt“ aus L4 bis L6.** In diesem Pfad hat keine Quelle `laden` erhalten, also liefert `neue_welt_wert()` der Test-Messung einen Wert ohne die alten Sätze. Das widerspricht Test-Messung Z.206 („Start, Testtage und Listen laufen weiter“) und AC-18 für diesen Pfad. ADR-0002 Z.516 meldet es als nicht blockierend. Bewertung: **niedrig, blockiert nicht.** Bei L4 und L5 ist der gewählte Platz lesbar, der reservierte Abschnitt `messung` also rettbar: Der Spielstand könnte ihn dekodieren und vor `neue_welt_wert()` an `laden` geben, sofern seine Version nicht neuer als der Build ist. Bei L6 ist nichts zu retten. Betroffen ist nur das Testsystem in einem seltenen Pfad.

## Abweichungen im Wortlaut (ohne Wirkung auf den Bau)

- **V8** — ADR-0007 Z.94: Die Schnittstelle zum Spielstand sei „offene Frage 1 und wird vor ADR-0002 Accepted entschieden“. Entschieden in ADR-0002 §15.
- **V9** — ADR-0007 Z.139 („bis dahin gilt die Regel … ohne feste Nummern“) und die Liste „Folge-Änderungen an anderen ADRs“ (Z.374 bis Z.378): alle drei Punkte sind erledigt.
- **V10** — ADR-0002 Z.223 („als GDD-Folge-Änderung gemeldet“, `logbuch`) und Z.228 („Wie die Bestätigung den Kern erreicht, regelt diese ADR nicht“): erledigt durch Zeitraffer Regel 18 bzw. ADR-0001 Entscheidung 7.
- **V11** — ADR-0001 Z.247: „Wer den Welt-Seed erzeugt, legt keine GDD fest“. Seit 86b12129 legen Kern Regel 26 und Einstieg Regel 4 das fest.
- **V12** — ADR-0006 Z.217 bis Z.218 (Folgeänderung an ADR-0001 offen) und Risks Z.276 („Nutzerentscheidung vor dem Epic Prognose“): beides erledigt.
- **V13** — ADR-0001 Z.65 „Depends On: None“ (siehe I7).
- **V14** — ADR-0003 Engine Compatibility Z.37 nennt die neuen APIs (`Crypto.generate_random_bytes`, eigenes Feature-Tag) nicht.

## Rückverfolgung: Zusammenfassung

| Status | 2026-12-10 | Commits 0099d349/86b12129 | 2026-12-11 (dieser Lauf) |
|---|---|---|---|
| 🟡 Gedeckt (Proposed) | 187 | 199 | 195 |
| 🟡 Vertrag (Proposed) | 16 | 16 | 16 |
| ⚠️ Teilweise | 23 | 11 | 16 |
| ❌ Geplant (spätere ADR) | 15 | 15 | 15 |
| ❌ Lücke ohne ADR | 0 | 0 | 0 |
| **Summe aktiv** | **241** | **241** | **242** |
| ✅ Accepted | 0 | 0 | 0 |
| entfallen | 1 | 1 | 1 |

- **Gedeckt insgesamt:** 203 (2026-12-10) → 211 (heute), also acht mehr; die Commits hatten 215 gezählt.
- **Geprüft wurden die zwölf Umstellungen von ⚠️ auf 🟡** aus den Commits. Bestätigt sind sieben: TR-einstieg-006, TR-identitaet-003, TR-identitaet-007, TR-ki-011, TR-messung-003, TR-spielstand-002, TR-spielstand-013. Wieder auf ⚠️ stehen fünf: TR-nachweis-003 (I3), TR-nachweis-004 (I2), TR-zeitraffer-007 und TR-messung-004 (I4), TR-oberflaeche-005 (I5).
- **Neu:** TR-kern-015 (Welt-Seed vom Host, Kern Regel 26 und Einstieg Regel 4; gedeckt durch ADR-0001 Entscheidung 7 und ADR-0003 §2).
- **Neu gefasst (`revised: "2026-12-11"`), IDs unverändert:** TR-einstieg-005 (Auslöser L10), TR-kern-009 (KI-Kommandos im Strom), TR-kern-012 (Gründung in Laden), TR-zeitraffer-007 (`logbuch` leer bei neuer Welt), TR-oberflaeche-005 (Sonderfall nach dem Bestätigen), TR-spielstand-013 (Meldung als Sheet, AC-40). TR-spielstand-003 passt schon seit dem 2026-12-10 zum neuen Wortlaut von Spielstand Regel 5.
- **Keine weitere neue Anforderung** aus den GDD-Änderungen: AC-38 mit Fake-Uhr über einen Test-Seam ist eine Testfestlegung im Rahmen von TR-spielstand-003.

Die vollständige Matrix steht in `docs/architecture/requirements-traceability.md`.

## Teilweise gedeckt (⚠️, 16)

Weiter offen aus den Läufen davor (11): TR-einstieg-001, TR-einstieg-009, TR-ereignisse-010, TR-fracht-010, TR-karte-012, TR-messung-007, TR-messung-008, TR-messung-009, TR-schiffe-008, TR-wirtschaft-004, TR-zeitraffer-004. Für TR-schiffe-008 gilt zusätzlich I1: Die Messung von AC-62 ist erst gültig, wenn der Messbau ohne Testlast läuft.

| Thema | TRs | Offen | Termin |
|---|---|---|---|
| Haken am Fensterende | TR-nachweis-004 | Aufrufweg Kern → Nachweis, Abfrage des nächsten `t_ende` (I2) | vor ADR-0006 Accepted |
| Parametertyp der Messung | TR-nachweis-003 | `Snapshot` gegen `LesesichtRegister`, Lesen mitten in der Scheibe (I3) | vor ADR-0006 Accepted |
| Eigene Abschnitte bei neuer Welt | TR-zeitraffer-007, TR-messung-004 | Quelle erhält den Wert der neuen Welt nicht (I4) | vor ADR-0002 Accepted |
| Rückmeldung der Prognose | TR-oberflaeche-005 | Anforderungsnummer des selbst gestarteten Laufs, unterdrückte Anforderung (I5) | vor ADR-0006 Accepted |

## Konflikte zwischen ADRs

**🔴 Konflikt ADR-0003 gegen ADR-0005 und ADR-0008 (Typ: Pattern/State, I1).** ADR-0003 Z.88 und ADR-0007 Z.162 setzen im Messbau `testbau`. ADR-0005 Z.282 und Z.455 sowie ADR-0008 Z.152 und Z.325 binden an `testbau` Testlast und Seams, die ausdrücklich nur Tests verlangsamen sollen. Beide zusammen umgesetzt, misst der Messbau nicht das Spiel. Lösungswege stehen bei I1. `docs/consistency-failures.md` existiert nicht und wird nicht angelegt.

Weitere Integrationsabweichungen ohne Widerspruch im engeren Sinn: I2 (Aufruf ohne Vertrag), I3 (Typ), I5 (Rückgabewert), I8 (Pfade), I12 (Leseweg-Zeile).

## ADR-Abhängigkeiten

`.claude/scripts/adr-dep-graph.sh`: 8 ADRs, 17 Kanten, kein `CYCLE`, kein `NO_DEPS_SECTION`, kein `UNFILLED_DEPS`. Reihenfolge unverändert:

1. ADR-0001 Simulationskern (Foundation; deklariert keine Abhängigkeit, siehe I7)
2. ADR-0004 Regeldaten (braucht ADR-0001)
3. ADR-0002 Spielstand (braucht ADR-0001, ADR-0004)
4. ADR-0005 Modulvertrag (braucht ADR-0001, ADR-0004)
5. ADR-0003 Host (braucht ADR-0001, ADR-0002, ADR-0004)
6. ADR-0006 Prognose/Nachweis (braucht ADR-0001, ADR-0002)
7. ADR-0007 Darstellung (braucht ADR-0001, ADR-0002, ADR-0003, ADR-0005)
8. ADR-0008 Test (braucht ADR-0001, ADR-0002, ADR-0003)

⚠️ Alle Kanten zeigen auf Proposed-ADRs. Wegen I7 hängen ADR-0001 faktisch auch an ADR-0004 und ADR-0006; eine gemeinsame Freigabe in einer Runde bleibt der einfachste Weg. ADR-0003 hängt nach den Ergänzungen zusätzlich an ADR-0007 (Messbau-Preset, `gruendung_bestaetigen`) und ADR-0002 §15; die Kante zu ADR-0002 ist deklariert, die zu ADR-0007 als Folgeänderung nicht nötig, weil ADR-0003 nur ein Preset und einen Dienst festlegt.

## Engine-Kompatibilität (Godot 4.7.2)

ADRs mit Abschnitt „Engine Compatibility“: 8 von 8. Alle nennen Godot 4.7.2. Keine veraltete API (`deprecated-apis.md` und `breaking-changes.md` nennen weder `Crypto`, `OS.has_feature` noch `queue_redraw`). E1 ist seit dem 2026-12-10 berichtigt. E2 bis E6 gelten unverändert (siehe Bericht vom 2026-12-10).

- **E9 — neue APIs ohne Beleg in der Engine-Referenz (`unverified`):** `Crypto.generate_random_bytes` für den Welt-Seed im Web-Export (ADR-0001 Z.247, ADR-0003 Z.97), `OS.has_feature` mit einem eigenen Feature-Tag eines Export-Presets (ADR-0003 Z.88; die Referenz zeigt nur `OS.has_feature("web")`, `modules/web-export.md` Z.57), `queue_redraw()` (ADR-0007 Z.161). Alle drei sind ältere APIs; das Risiko ist niedrig. Vorschlag: im ersten Bau-Spike prüfen und in ADR-0003 „Engine Compatibility“ aufnehmen (V14). Als Rückfall für den Seed taugt `crypto.getRandomValues` über `JavaScriptBridge` im Host.
- **E10 — Schlüsselbereich beim Kürzen (W3C IndexedDB, nicht Engine):** Text-Schlüssel ordnen vor binären Schlüsseln (ADR-0002 Z.107, richtig nach W3C IndexedDB 3.0, Schlüsselvergleich). Ein Bereich nur mit Obergrenze (`IDBKeyRange.upperBound(bis)`) umfasst deshalb auch `waechter` und `ersetzen_offen` und würde sie beim Kürzen löschen. `loeschen_bis` (Z.351) muss als Untergrenze den leeren binären Schlüssel setzen (`IDBKeyRange.bound(new ArrayBuffer(0), bis)`). Das ist schon in den Guidelines verlangt („überspringen“); die Umsetzung sollte es ausdrücklich nennen und `FakeAdapter` es nachbilden.

### Engine Specialist Findings

- **E7 — `EigenabschnittQuelle extends RefCounted` gegen Knoten (ADR-0002 Z.216, Z.321).** GDScript erbt nur einfach. Einstieg und Zeitraffer sind Darstellungsknoten (ADR-0007) und können `EigenabschnittQuelle` nicht selbst implementieren. Die ADR sollte je Eigentümer ein eigenes `RefCounted`-Objekt nennen, das den Wert hält und vom Knoten nur gelesen und geändert wird. Das passt zu „Der Eigentümer setzt seine Werte sofort in seinem Speicher“ und hält den Wert unabhängig vom Lebenszyklus der Szene; der Host kann es vor `laden_starten` anmelden, auch wenn die Szene noch nicht steht. Quelle: Sprachregel, nicht API (`current-best-practices.md` zeigt `@abstract` nur mit einfacher Vererbung).
- **E8 — Form von `@abstract` (ADR-0002 Z.290, Z.321, Z.343).** ADR-0002 schreibt `@abstract class_name … extends RefCounted` in einer Zeile. ADR-0005 Z.392 verlangt die Annotation in eigener Zeile, und `current-best-practices.md` Z.34 bis Z.35 zeigt nur diese Form. ADR-0006 ist angeglichen, ADR-0002 nicht. Ob die einzeilige Form in 4.7.2 parst: `unverified`. Berichtigen im selben Zug wie I4.
- **I10 aus Engine-Sicht:** Godot-Signale rufen verbundene Methoden ohne `CONNECT_DEFERRED` synchron auf; ein „sofort“ gemeldetes Ergebnis kommt deshalb vor der Rückgabe der Auftrags-ID an. Das ist Engine-Praxis, nicht in der Referenz belegt.
- **Bestätigt:** Der Haken `fensterende_erreicht` läuft innerhalb der Scheibe am Ereignisrand und braucht keine Knoten; das passt zu „Der Kern darf nie `Node` … verwenden“. `KarteSeams` als eigene Klasse ohne Knoten passt zu ADR-0008 §6. `Crypto` im Host (nicht im Kern) hält die Regel „kein freier Zufall im Kern“ ein.

**GDD-Revisionsvermerke (Phase 5b):** keine. Keine HIGH-RISK-Engine-Feststellung widerspricht einer GDD-Annahme. I4 und K2 betreffen GDD-Regeln (Zeitraffer Regel 18, Test-Messung Edge Case „neue Welt“), die richtig sind; die Lücke liegt in ADR-0002. Die Systemübersicht bleibt unverändert.

## Abdeckung von `architecture.md`

- Alle 20 MVP-Systeme stehen in Schichtenkarte und Module Ownership; keine verwaiste Architektur.
- Die Open Questions sind nachgezogen; die erledigten Zeilen stimmen mit den ADRs überein. Der Termin „Bitte aktualisieren“ für das Web-Plattform-Bündel (V5) ist berichtigt.
- **A1 — Die neuen Schnittstellen fehlen in den normativen Abschnitten:**
  - Z.183 „Presentation ruft nur `LesesichtPort`, `EreignisstromPort` und (nur Oberfläche) `KommandoPort`“ widerspricht `PrognosePort` (Oberfläche), `Host.gruendung_bestaetigen` (Gründungsblatt, Streifen) und `EigenabschnittQuelle` (Einstieg, Zeitraffer implementieren sie).
  - Z.75 (Kern stellt bereit) nennt `PrognosePort` nicht; Z.78 (Spielstand) nennt weder `welt_anlegen` noch `EigenabschnittQuelle`; Z.77 nennt den `HausfarbenLeser` an den Kern nicht.
  - Z.159 nennt `KommandoPort` „einzige Schreibschnittstelle“ ohne die Ausnahme Startzustand (ADR-0001 Entscheidung 7).
  - Data Flow 1 (Z.99 bis Z.105) nennt `Kern.scheibe` und `snapshot_wenn_neu`, nicht `Kern.bild()` mit der Prognose-Warteschlange; ein Datenfluss „Gründung“ fehlt.
  - Vorschlag: mit den Freigaben nachziehen, spätestens vor `/create-control-manifest`, weil das Manifest die Grenzen aus Z.183 übernimmt.

## Empfehlung je ADR

| ADR | Empfehlung | Nötiger Schritt vor der Freigabe |
|---|---|---|
| ADR-0001 Simulationskern | **noch nicht freigabefähig**, klein | I2 (Aufrufweg in Entscheidung 3, Z.189) und I3 (Typ in Z.204, Z.296) zusammen mit ADR-0006 schließen. Empfohlen im selben Zug: I7 (Typen hier festlegen oder gemeinsame Freigabe), I9, I10, V11, V13. Danach mit Revisionsklausel „Messung an Prüfpunkt A“. |
| ADR-0002 Spielstand | **noch nicht freigabefähig**, klein | I4 (ein Satz in §15/§16). Im selben Zug E7, E8, V10. I6 und K1 dürfen offen bleiben, wenn ihr Termin festgehalten wird (Presentation-Epics bzw. erste Spielstand-Story). Danach mit Klausel „WebKit-Rollback-Test“. |
| ADR-0003 Host | **noch nicht freigabefähig**, klein | I1: Messbau setzt `messbau`, nicht `testbau`. Im selben Zug V14 (E9). Danach mit Revisionsklausel „Messung an Prüfpunkt A“. |
| ADR-0004 Regeldaten | **freigabefähig** | Keiner. Der `HausfarbenLeser` ist schlüssig. Falls I7 über eine Schnittstelle in ADR-0001 gelöst wird, nennt ADR-0004 §4 sie als implementiert. |
| ADR-0005 Modulvertrag | **freigabefähig** | Keiner, wenn I2 über einen Port gelöst wird. Bei Lösung über einen Hook im `Fachsystem` diese Ergänzung vorher. Im selben Zug I12 und `LesesichtRegister` als Klasse (I3). |
| ADR-0006 Prognose/Nachweis | **noch nicht freigabefähig**, klein | I2, I3, I5; im selben Zug I8, I9 (`lauf_verwerfen` in der Warteschlange), V12. Danach mit Revisionsklausel „Messung an Prüfpunkt A“. |
| ADR-0007 Darstellung | **noch nicht freigabefähig**, klein | I1 (§5 Bauausschluss und Key Interfaces auf `messbau`). Im selben Zug I11, V8, V9. |
| ADR-0008 Test und Messung | **noch nicht freigabefähig**, klein | I1: §6 und §7 trennen `testbau` und `messbau`, Ausnahme „Messbau-Steuerung“ im Scan. Im selben Zug Fixture-Leser für den `HausfarbenLeser` und Fake-Quellen für `EigenabschnittQuelle` nennen. |

**Reihenfolge.** Unverändert ADR-0001 → ADR-0004 → ADR-0002 → ADR-0005 → ADR-0003 → ADR-0006 → ADR-0007 → ADR-0008. Empfohlen bleibt eine gemeinsame Runde, nachdem I1 bis I5 geschlossen sind; ADR-0004 und ADR-0005 könnten vorab gehen, gewinnen allein aber nichts, weil sie an ADR-0001 hängen.

## Was vor Accepted noch fehlt: Stand gegenüber dem 2026-12-10

| Punkt aus dem letzten Review | Stand 2026-12-11 |
|---|---|
| 1a Schnittstelle der eigenen Abschnitte | erledigt (ADR-0002 §15); neue Lücke I4, Klarstellung E7 |
| 1b Gründungsweg im `SpeicherPort` | erledigt (ADR-0002 §16, ADR-0001 Entscheidung 7) |
| 1c Beanspruchen scheitert bei geöffneter Datenbank | erledigt (ADR-0002 §17; GDDs nachgezogen) |
| 1d WebKit-Rollback-Test | trägt die Klausel |
| 2a Steuerweg der Prognose | erledigt (`PrognosePort`); neue Lücke I5 |
| 2b TR-nachweis-003, -004 | geregelt (ADR-0006 §3); neue Lücken I2, I3 |
| 2c Prüfpunkt A | trägt die Klausel; Gültigkeit der Messung hängt an I1 |
| 3a Belegung der 6 Werte, KI-Kommandos im Strom | erledigt (ADR-0007 §3, ADR-0005 §4); Kleinigkeit I11 |
| 3b Erzwungenes Zeichnen für AC-62 | erledigt (`KarteSeams.zeichnen_erzwingen`); neuer Konflikt I1 |
| 4a `hausfarbe_hex` | erledigt (`HausfarbenLeser`) |
| 4b Klasse-B-Werte des Nachweises zur Darstellung (TR-einstieg-009) | offen, Termin vor `/create-epics` der Presentation-Schicht |
| I1 Uhrweg (2026-12-10) | erledigt |
| I2 Meldung nach gescheitertem Ersetzen (2026-12-10) | Träger erledigt (Marke `ersetzen_offen`); Anzeigeweg siehe I6 |
| E1 | erledigt |
| V4 bis V7 | erledigt in 0099d349 |

## Vor dem Gate-Check

| Punkt | Stand |
|---|---|
| `tests/unit/`, `tests/integration/` | ✅ vorhanden |
| `.github/workflows/tests.yml` | ✅ vorhanden |
| `design/accessibility-requirements.md` | ✅ vorhanden |
| `design/ux/interaction-patterns.md` | ✅ vorhanden |
| `docs/architecture/control-manifest.md` | ❌ fehlt; `/create-control-manifest` nach den Freigaben und nach A1 |

## Routineentscheidungen dieses Laufs

- Der Lauf hat keine ADR, keine GDD und nicht `architecture.md` bearbeitet und keinen Status gesetzt.
- Der Welt-Seed vom Host ist eine neue Anforderung (TR-kern-015), keine Revision von TR-kern-011: Er betrifft die Herkunft des Seeds, nicht die Speicherung.
- Sechs Registry-Einträge sind neu gefasst (`revised: "2026-12-11"`); Registry `version` 3, `last_updated` 2026-12-11. `registry.sh validate` meldet keinen Befund.
- Fünf Matrixzeilen stehen wieder auf ⚠️ (siehe Rückverfolgung). Die Quellzeile der Matrix nennt jetzt diesen Bericht und Commit 86b12129.
- Die Freigabefragen des Skills (Phasen 5b, 8 und 9) entfallen; der Nutzer hat das Review beauftragt und die Schreibrechte für Bericht, Registry und Matrix an die koordinierende Session delegiert.
- `docs/consistency-failures.md` existiert nicht und wird nicht angelegt, obwohl I1 ein 🔴-Konflikt ist.
- Die Systemübersicht bleibt unverändert (keine GDD-Revisionsvermerke).

## Nächste Schritte

1. I1 entscheiden (empfohlen: eigener Schalter `messbau`) und in ADR-0003, ADR-0007 und ADR-0008 nachziehen.
2. I2 und I3 gemeinsam in ADR-0006 und ADR-0001 schließen (empfohlen: Port `FensterGrenzePort`, Parameter `LesesichtRegister`); I5 in ADR-0006.
3. I4 in ADR-0002 §15/§16 schließen, mit E7 und E8.
4. Die Wortlaut-Punkte V8 bis V14 und A1 im selben Zug berichtigen.
5. Alle acht ADRs in einer Runde freigeben, mit den Klauseln des Nutzers.
6. K1 vor der ersten Story des Spielstands entscheiden; I6 und TR-einstieg-009 vor `/create-epics` der Presentation-Schicht.
7. `/create-control-manifest`, danach erneuter `/gate-check pre-production`. Ein erneuter `/architecture-review` lohnt sich, wenn die Lösungen zu I1 bis I5 eine Signatur ändern.

---

## Nachtrag: Re-Review der Korrekturen (2026-12-11)

> Gezieltes Re-Review der Korrekturen aus Commit 24e22d57 („fix blocking review findings I1-I5 in ADRs“). Die Korrekturen stammen nicht aus diesem Lauf; sie wurden unvoreingenommen und gegeneinander geprüft. Geprüft wurden alle Stellen in ADR-0001 bis ADR-0008 und `architecture.md`, die der Commit berührt, die neu eingeführten Schnittstellen gegeneinander sowie die GDD-Texte Entscheidungs-Oberfläche Regel 15, Spielstand (Regel 1, Edge Cases „neue Welt“, AC-38), Simulationskern Regel 17 und AC-56, Test-Messung (Edge Case „neue Welt“, AC-18, AC-27) und Zeitraffer Regel 18. Engine-Aussagen sind gegen `docs/engine-reference/godot/` geprüft. Dieser Nachtrag ändert keine ADR, keine GDD und nicht `architecture.md` und setzt keinen Status. Es ist das einzige Re-Review; die Befunde sind deshalb so gefasst, dass sie ohne weiteren Lauf behoben werden können.

Stand: Commit 24e22d57

Reviewed-Content-Hash: docs/architecture/adr-0001-simulationskern.md 2f9f392a5457a9b4eb9c64db5b2d176b521cf776
Reviewed-Content-Hash: docs/architecture/adr-0002-spielstand-und-speicher-port.md 7358da35ee19c9f8ac36338b8f5fe502cf2460dc
Reviewed-Content-Hash: docs/architecture/adr-0003-host-hauptschleife-web-plattform.md 07cef4a8dfd98df1ec1117612902a6ed66dbd32d
Reviewed-Content-Hash: docs/architecture/adr-0004-regeldaten-weltdaten-datenformat.md 54ec72433888afacd8de6b3b2cbaa1b6497b559a
Reviewed-Content-Hash: docs/architecture/adr-0005-fachsystem-modulvertrag.md 195cbac5e14978e47f581f173ce5ca9765530772
Reviewed-Content-Hash: docs/architecture/adr-0006-prognose-nachweis-pipeline.md 1925762ee2bc89b3009c98a2a8923f656daf3967
Reviewed-Content-Hash: docs/architecture/adr-0007-darstellung-lesesichten-ereignisstrom.md 0622934bac7cc3a895b416089ae5f8ed398e5b33
Reviewed-Content-Hash: docs/architecture/adr-0008-test-und-messinfrastruktur.md 670cc59f7e2c7ccc2c68591e678a781a3bff7807
Reviewed-Content-Hash: docs/architecture/architecture.md 3c02784ffb241bc78d7b7b508a9192f751521f1a
Reviewed-Content-Hash: docs/architecture/tr-registry.yaml e88a78c68a546105572b6d3509406340ffd44802
Reviewed-Content-Hash: design/gdd/simulationskern.md 3d3ae872b9acd57d904499f8054c0f7e9aa43e7d
Reviewed-Content-Hash: design/gdd/spielstand.md 88e936bbba4520dc79bdaf802a7490c98b6a276a
Reviewed-Content-Hash: design/gdd/entscheidungs-oberflaeche.md 296bf86d60d307af7f904b403e1c78048ef79962
Reviewed-Content-Hash: design/gdd/test-messung.md 3871dba78946eb869d6859fb7630a87f36c657be
Reviewed-Content-Hash: design/gdd/zeitraffer-rueckkehr-logbuch.md 62214a662d1bf1edeabb1e8e855d865163cd8358
Reviewed-Content-Hash: docs/engine-reference/godot/current-best-practices.md f8813a42751708fc57825b3c48db1af3c215ec8f
Reviewed-Content-Hash: docs/engine-reference/godot/modules/web-export.md 10279cfdcf0bee9b5a29f2fa991aebd6d1a09be1
Reviewed-Content-Hash: .claude/skills/architecture-review/references/8-write.md bf6d8946fc7b9e19eda7f65503a5c8f593a0d2b1

### Urteil je Befund

| Befund | Urteil | Begründung |
|---|---|---|
| I1 Messbau gegen Testbau | **behoben** | Jede Nennung von `testbau` sagt jetzt, dass der Host `false` übergibt und nur das Testgerüst `true` (ADR-0003 Z.88, ADR-0005 Z.286, ADR-0008 Z.154, Z.156, Z.249 bis Z.250). Der Schalter `messbau` ist in ADR-0003 Z.88, ADR-0005 Z.302 und Z.317, ADR-0007 Z.164 und Z.237 sowie ADR-0008 Z.156, Z.177 und Z.250 durchgezogen; die Scan-Ausnahme steht in ADR-0008 Z.158. Keine alte Formulierung „übergibt daraus den Schalter `testbau`“ ist übrig. Offen bleiben Folgepunkte ohne Wirkung auf den Widerspruch selbst: R2 (Klasse `KernEinstellungen` fehlt), R3 (Web-Testbau), R4 (Messbau-Steuerung). |
| I2 Aufrufweg `fensterende_erreicht` | **teilweise** | Aufrufweg (Port, Anmeldung durch Host bzw. Testgerüst vor dem Laden), gespeicherte Grenze und Form (b) sind schlüssig und in ADR-0001 Z.113, Z.192 bis Z.195, Z.289 bis Z.290, ADR-0003 Z.97, ADR-0005 Z.224 und ADR-0006 Z.147 bis Z.153 gleichlautend. Die Grenze kann für den Hauptfall aber nicht entstehen: Kein Satz in einer ADR sagt, wie der Nachweis die bestätigte Zielzeit des Öffnens erfährt, weder live noch nach dem Laden. Die Neuabfrage „nach dem bestätigten Schreiben von `zuletzt_aktiv` und `zielzeit`“ (ADR-0001 Z.194, ADR-0006 Z.151) fragt deshalb eine Zahl ab, die der Nachweis nicht kennen kann. Die zweite Neuabfrage hängt an der Meldung `kommando_angenommen`, deren Empfang keine Signatur hat. Siehe R1. |
| I3 Parametertyp von `messwerte_lesen` | **behoben** | `messwerte_lesen(sichten: LesesichtRegister, t_s: int)` steht in ADR-0006 Z.232, `LesesichtRegister` ist in ADR-0005 Z.120 und Z.390 bis Z.398 als Klasse festgelegt, je Verlauf eines (ADR-0001 Z.210, Z.305). Der Parametertyp `Snapshot` ist an `messwerte_lesen` nirgends mehr übrig; der überholte Kommentar in ADR-0006 ist gestrichen. Der Aufrufweg zum Lesen am Zwischenstand und am Halt des Kontrollverlaufs ist dagegen offen (R1 c und d). |
| I4 `EigenabschnittQuelle` und neue Welt | **behoben** | ADR-0002 Z.224, Z.234, Z.236 und Z.333 bis Z.338 legen fest: `neue_welt_wert()` ändert keinen Zustand, wird einmal je Quelle gezogen, und nach `&"ok"` bzw. `&"nicht_verfuegbar"` erhält jede Quelle `laden(wert)` unmittelbar vor `welt_angelegt`; bei `&"gescheitert"` und `&"woanders_geoeffnet"` keine. Das passt zu Zeitraffer Regel 18, Test-Messung Edge Case „neue Welt“, AC-18 und AC-27 (der Besuchssatz der neuen Welt entsteht beim Übergang nach Live, also nach `laden`) und zu Spielstand Edge Case „neue Welt angelegt“. Unberührt offen bleiben E7, E8 (ADR-0002 Z.291, Z.322) und V10 (Z.223, Z.229); sie blockieren nicht. |
| I5 Anforderungsnummer | **behoben** | ADR-0006 Z.114 bis Z.119 und Z.195 bis Z.198 sowie ADR-0005 Z.223 legen einen einzigen Zähler fest; der selbst gestartete Lauf erhält im Augenblick der Annahme eine Nummer und steht in derselben Warteschlange, eine unterdrückte Anforderung gibt dessen Nummer zurück und reiht nichts ein. Die Regel der Oberfläche „Nummer ≥ letzte ist aktuell“ ist mit allen Reihenfolgen verträglich, die geprüft wurden (Anforderung und Bestätigen im selben Bild, „Katalog neu lesen“ vor und nach dem Abarbeiten der Warteschlange, 0 Forks, Wartet). Die verbliebenen Treffer „streng steigend“ betreffen `snapshot_id` (ADR-0007 Z.85, Z.220) und sind richtig, keine Reste. Die Nummer des selbst gestarteten Laufs hängt an der Meldung `kommando_angenommen` (ADR-0006 Z.112, Z.116). Für die Prognose ist das ein Aufruf innerhalb des Kerns, weil der Kern `PrognosePort` selbst implementiert (ADR-0001 Z.110) und das Bestätigen an Kernzuständen und der eigenen Meldung des Kerns hängt (ADR-0006 Z.107); die Lücke R1 (a) betrifft nur den Weg zum Nachweis in der Feature-Schicht. TR-oberflaeche-005 hält deshalb. Als Wortlaut offen bleiben I8 (Pfade) und I12 (Zeile Prognose in ADR-0005 Z.223 ohne `kommando_angenommen`). Folgepunkte siehe R6. |

### Neue Befunde

| ID | Schwere | Kurz | Stellen | Blockiert Accepted |
|---|---|---|---|---|
| R1 | hoch | `FensterGrenzePort` deckt nur zwei von sieben nötigen Aufrufen Kern → Nachweis; Zielzeit, Zwischenstand, Annahme und Halt des Kontrollverlaufs haben keinen Weg | ADR-0001 Z.113, Z.133, Z.194 bis Z.195, Z.315; ADR-0006 Z.140, Z.143 bis Z.144, Z.148, Z.151, Z.154, Z.228 bis Z.245; ADR-0005 Z.224, Z.340 bis Z.380; ADR-0002 Z.103, Z.314 bis Z.318 | ja: ADR-0001, ADR-0006; ADR-0002 nur für zwei Felder in `LadeErgebnis` |
| R2 | mittel | Klasse `KernEinstellungen` ist nirgends definiert; `Kern._init` hat keinen Parameter dafür | ADR-0001 Z.279 bis Z.280; ADR-0003 Z.88; ADR-0005 Z.286, Z.317, Z.414; ADR-0008 Z.154, Z.156, Z.249 | nein (im Freigabe-Zug beheben) |
| R3 | mittel | Web-Testbau aus Spielstand AC-38 und Golden-Run im Browser passen nicht zur Regel „der Host übergibt immer `false`“ | `design/gdd/spielstand.md` Z.460; ADR-0003 Z.88; ADR-0008 Z.142 bis Z.150, Z.154 | nein (vor der ersten Story des Spielstands bzw. vor dem ersten Golden-Run) |
| R4 | niedrig | „Messbau-Steuerung“ ohne Klasse und Pfad; Sonden außerhalb des Kerns können `KernEinstellungen.messbau` nicht lesen | ADR-0008 Z.158, Z.177, Z.180 bis Z.183; ADR-0007 Z.164 | nein |
| R5 | niedrig | Nutzerliste des `LesesichtRegister` unvollständig | ADR-0005 Z.120, Z.221, Z.267 bis Z.270, Z.280, Z.286 | nein |
| R6 | niedrig | Folgepunkte zu I5: Begriff „Laufnummer“ ist im Kern schon belegt; Zähler bei der Gründung offen; Regel der Oberfläche fehlt in ADR-0007 | ADR-0006 Z.114, Z.119; ADR-0001 Z.249; `design/gdd/simulationskern.md` Z.64, Z.603 | nein |
| R7 | niedrig | Wortlaut: verdrehter Satz zum Register, Platzhalter `(…, t_ende)`, `Snapshot` weiter ohne Definition in ADR-0001, I7 wächst um `FensterGrenzePort` | ADR-0001 Z.210, Z.304, Z.315; ADR-0006 Z.144 | nein |

#### R1 — Der Port des Nachweises ist unvollständig (blockierend)

**Stand.** Seit 24e22d57 ist `FensterGrenzePort` der einzige festgelegte Weg vom Kern zum Nachweis. Er trägt `naechste_grenze_s()` und `fensterende_erreicht(t_ende, sichten)`. Der Kern braucht aber mindestens vier weitere Aufrufe, die heute keine Signatur und keinen Weg haben:

- **(a) Annahme eines Spielerkommandos.** ADR-0005 Z.224 nennt die Meldung `kommando_angenommen(kommando, log_index, zeit, wirkung)` an den Nachweis. Der `Fachsystem`-Vertrag (ADR-0005 Z.340 bis Z.380) hat dafür keinen Hook, und kein Port trägt sie. An dieser Meldung hängen die Neuabfrage der Grenze (ADR-0001 Z.194, ADR-0006 Z.151), das Anlegen der Fenster und Aufträge (ADR-0006 Z.128 bis Z.138) und die Grenze aus `fenster_max_s`.
- **(b) Bestätigte Zielzeit des Öffnens.** `t_ende` eines Fensters, das ein Öffnen beendet, steht fest, sobald `zuletzt_aktiv` und `zielzeit` bestätigt geschrieben sind (ADR-0006 Z.154; Simulationskern Regel 17: „Bis dahin rechnet der Kern nicht“). Der Kern schreibt diese Werte über `SpeicherPort.klein_schreiben` (ADR-0002 Z.305), der Nachweis erfährt sie aber nie. Nach dem Laden gilt dasselbe: `LadeErgebnis` (ADR-0002 Z.314 bis Z.318) hat kein Feld für `zuletzt_aktiv` oder `zielzeit`, und die Ladereihenfolge (ADR-0002 §9, Z.164 bis Z.187) nennt weder `zuletzt_aktiv` noch `zielzeit` noch den Store `klein` (Suche ohne Treffer). Damit hat der Hauptfall von TR-nachweis-004, das Ergebnis beim Öffnen, kein `t_ende`, und die Neuabfrage nach dem Schreiben bleibt wirkungslos.
- **(c) Messwerte am Zwischenstand `t_z`.** ADR-0006 Z.143 verlangt, die Werte „aus demselben Stand, aus dem der Zwischenstand serialisiert wird“ zu lesen. Den Zwischenstand legt der Kern an (ADR-0006 Z.124), `messwerte_lesen` liegt im Nachweis-Modul (ADR-0006 Z.228 bis Z.232). Keine ADR nennt den Aufruf. Der Form-(b)-Aufruf trifft zwar denselben Stand, wird aber nur als Sichern des alten Fensters beschrieben und kehrt ohne offenes Fenster ohne Wirkung zurück (ADR-0006 Z.148); das allererste Fenster hätte so nie Werte an `t_z`.
- **(d) Messwerte am Halt des Kontrollverlaufs.** Kontrollrechner liegen im Planer des Kerns (ADR-0006 Z.84 bis Z.92, ADR-0001 Z.143 bis Z.148), und der Kern spielt Kontrollverläufe selbst ab (ADR-0001 Z.133). Am Halt „liest der Kontrollrechner `messwerte_lesen(…, t_ende)`“ (ADR-0006 Z.144), also ein zweiter Aufruf Kern → Nachweis ohne Weg. Ebenso offen ist, wie der Kern die Auftragsliste erhält, die der Nachweis anlegt (ADR-0001 Z.133, ADR-0006 Z.128 bis Z.138).
- **(e) Form (b) ohne Log-Index.** Für die `HaltMarke` der Kontrollverläufe des geschlossenen Fensters braucht der Nachweis den Log-Index des neuen Eingriffs (ADR-0006 Z.208). `fensterende_erreicht(t_ende, sichten)` übergibt ihn nicht, und die beiden Formen sind am Aufruf nicht zu unterscheiden.
- **(f) Neue Welt und Laden.** Nach `welt_gruenden` fragt der Kern die Grenze neu (ADR-0001 Z.194). Behält der Nachweis dabei Fenster der alten Welt, liefert er eine alte Grenze, und der erste Vergleich sichert einen falschen Wert. Keine ADR sagt, wie der Nachweis vor dieser Neuabfrage seine Fensterdaten verwirft bzw. nach dem Laden aus `verwaltung` erhält.

**Bewertung.** Nach dem Maßstab dieses Reviews (eine Lücke, die Programmierer erfinden müssten) blockiert R1 ADR-0006 und ADR-0001. TR-nachweis-003 und TR-nachweis-004 bleiben deshalb auf ⚠️. Das ist auch die Antwort auf den offenen Punkt des Fix-Agenten: Das fehlende Lesen an `t_z` blockiert, ist aber nur ein Teil derselben Lücke.

**Vorschlag (einfügefertig).** Den Port zu einem vollständigen Eingang des Nachweises erweitern. Der Name `FensterGrenzePort` kann bleiben; empfohlen ist `NachweisPort`, dann einheitlich in ADR-0001 (Port-Tabelle, Entscheidung 3, Key Interfaces), ADR-0003 §2, ADR-0005 Z.224, ADR-0006 und `architecture.md` (Module Ownership).

```gdscript
## src/kern/ports/nachweis_port.gd (Re-Review 2026-12-11, R1)
## Einziger Weg des Kerns zum Nachweis. Vom Nachweis implementiert, vom Host bzw. Testgerüst
## vor dem Laden mit Kern.nachweis_anmelden() angemeldet. Nur der Hauptverlauf und der Planer
## des Kerns rufen ihn, nie ein Fork. Kein Aufruf ändert Simulationszustand oder Prüfsumme.
@abstract
class_name NachweisPort extends RefCounted
## Kleinstes feststehendes t_ende eines offenen Fensters ohne gesicherten Hauptwert; −1, wenn keines.
@abstract func naechste_grenze_s() -> int
## Form (a): vor_log_index = −1, vor dem ersten Ereignis bzw. Vorrücken nach t_ende.
## Form (b): vor_log_index = Log-Index des ersten Eingriffs eines Besuchs, vor dessen Wirkung.
## Sichert den Hauptwert über messwerte_lesen(sichten, t_ende) genau einmal je Fenster; sonst ohne Wirkung.
@abstract func fensterende_erreicht(t_ende: int, vor_log_index: int, sichten: LesesichtRegister) -> void
## Die Zielzeit eines Öffnens, das ein Fenster beendet, steht bestätigt in klein (Kern Regel 17).
## Ohne Wirkung für ein Fenster mit schon festem t_ende (Nachweis AC-55).
@abstract func zielzeit_bestaetigt(t_ziel: int) -> void
## Vor jedem ersten Eingriff eines Besuchs, auch ohne offenes Fenster und bei der Wiedergabe,
## aus dem Stand des neuen Zwischenstands. Der Nachweis liest messwerte_lesen(sichten, t_z) und
## hält die Werte für das Fenster, das die folgende Annahme dieses Eingriffs öffnet.
@abstract func zwischenstand_angelegt(t_z: int, eingriff_log_index: int, sichten: LesesichtRegister) -> void
## Nach der Wirkung jedes angenommenen Spielerkommandos im Hauptverlauf (Live und Wiedergabe).
## Rückgabe: neue oder geänderte Kontrollaufträge des Fensters (leer, wenn keine).
@abstract func kommando_angenommen(kommando: Kommando, log_index: int, zeit: int, wirkung: Wirkung) -> Array[KontrollAuftrag]
## Am Halt eines Kontrollverlaufs; sichten ist das Register des KernFork (ADR-0001 Entscheidung 4).
## ohne_eingriff: Eingriffs-ID des weggelassenen Eingriffs, 0 für den Verlauf ohne alle.
@abstract func kontrolle_am_halt(t_z: int, ohne_eingriff: int, t_ende: int, sichten: LesesichtRegister) -> void
## Nach dem Laden und nach welt_gruenden, bevor der Kern naechste_grenze_s() zum ersten Mal fragt:
## Der Nachweis übernimmt seine Fensterdaten aus verwaltung bzw. verwirft sie bei einer neuen Welt.
@abstract func zuruecksetzen(fensterdaten: Variant) -> void

# Ergänzung am Kern (ADR-0001 Key Interfaces), ersetzt fenster_grenze_anmelden:
# func nachweis_anmelden(port: NachweisPort) -> void
```

`KontrollAuftrag` ist ein Kern-Typ (ADR-0001 Key Interfaces oder ADR-0006 Key Interfaces unter `src/kern/`) mit den Feldern aus ADR-0006 Z.133 bis Z.138: Fenster (`t_z`), Eingriffs-ID (0 für „ohne alle“), Kommando-Art, Ziel, alter und neuer Wert, gezahlter Betrag, Versuchszähler und Status. Der Kern legt die Aufträge in `verwaltung` ab, führt Versuche und Status und baut daraus die Kontrollrechner. Wer `KontrollAuftrag` lieber im Nachweis lässt, beschreibt stattdessen in ADR-0006 §1, dass Kontrollrechner `Rechner`-Implementierungen des Nachweises sind, wer sie beim Planer anmeldet, und dass sie am Halt selbst `messwerte_lesen(fork.register, t_ende)` rufen; dann entfällt `kontrolle_am_halt`.

Reihenfolge im Hauptverlauf beim ersten Eingriff eines Besuchs (einfügefertig für ADR-0001 Entscheidung 3 und ADR-0006 §3):

1. Alle Ereignisse der Sekunde t, deren KI-Kommandos und die Spielerkommandos mit kleinerem Log-Index laufen.
2. `fensterende_erreicht(t, log_index, register)` sichert ein offenes altes Fenster (Form (b)).
3. `zwischenstand_angelegt(t, log_index, register)`; der Kern serialisiert den Zwischenstand. Beide lesen nur, ihre Reihenfolge untereinander ist frei.
4. Die Wirkung des Eingriffs (`kommando_anwenden`).
5. `kommando_angenommen(…)`; der Kern legt die zurückgegebenen Aufträge ab.
6. Der Kern fragt `naechste_grenze_s()` neu.

Für weitere Eingriffe desselben Besuchs entfallen die Schritte 2 und 3.

Zielzeit (einfügefertig für ADR-0001 Entscheidung 3 und ADR-0006 §3 „Einmalig“): „Stellt der Kern ein Öffnen fest, das ein Fenster beendet (Kern Regel 17), schreibt er `zuletzt_aktiv` und `zielzeit` über `klein_schreiben` und rechnet erst nach der Bestätigung. Unmittelbar danach ruft er `zielzeit_bestaetigt(t_ziel)` und dann `naechste_grenze_s()`. Nach dem Laden ruft er `zielzeit_bestaetigt` mit dem Wert aus `LadeErgebnis.zielzeit`, wenn er ≥ 0 ist, nach `zuruecksetzen` und vor der ersten Abfrage der Grenze.“ In ADR-0002 Key Interfaces `LadeErgebnis` um zwei Felder ergänzen und in §9 Schritt 3 oder 4 nennen, dass der Spielstand sie aus `klein` füllt:

```gdscript
var zuletzt_aktiv: int          # aus klein; −1, wenn nicht vorhanden (Kern Regel 17)
var zielzeit: int               # bestätigte Zielzeit eines endenden Fensters aus klein; −1, wenn keine
```

Folgeänderungen im selben Zug: ADR-0005 Z.224 (Zeile Nachweis: alle Aufrufe über den Port, kein Hook), ADR-0003 Z.97 (Anmeldung unter neuem Namen), ADR-0006 Z.144 (Kontrollrechner am Halt), ADR-0001 Z.133 (Nachweis liefert Aufträge über die Rückgabe von `kommando_angenommen`), `architecture.md` Module Ownership.

> **Erledigt 2026-12-11.** `NachweisPort` ersetzt `FensterGrenzePort`; Klasse, Signaturen und `KontrollAuftrag` stehen in ADR-0001 Key Interfaces (`src/kern/ports/nachweis_port.gd`, `src/kern/kontroll_auftrag.gd`), ADR-0006 verweist nur. Die sechs Schritte, die bestätigte Zielzeit, Fensterdaten und Kontrollverläufe stehen in ADR-0001 Entscheidung 3, `zuruecksetzen(null)` in Entscheidung 7; ADR-0006 §3, ADR-0005 Abschnitt 7, ADR-0003 §2 (`Kern.nachweis_anmelden`) und `architecture.md` sind nachgezogen; `LadeErgebnis.zuletzt_aktiv` und `.zielzeit` stehen in ADR-0002 Key Interfaces und §9 Schritt 3. Drei Ergänzungen zum Vorschlag: `kontrolle_nicht_ermittelt(t_z, ohne_eingriff, grund)`, weil Verdrängung, erschöpfte Versuche und Regeldaten-Wechsel auf Kernseite entstehen und der Nachweis ein Fenster sonst nie freigäbe (Nachweis Regel 7), dazu die Regel, dass der Kern Aufträge über (`t_z`, Eingriffs-ID) zusammenführt und `versuche`, `status` und `halt` behält; `fensterdaten_lesen() -> Variant` als Gegenstück zu `zuruecksetzen`, weil der Nachweis kein `Fachsystem` ist und sonst kein Weg seiner Fensterdaten nach `verwaltung` bestand; `zielzeit_bestaetigt` wirkt nur auf ein offenes Fenster mit `t_z` < `t_ziel` ohne festes `t_ende`, damit eine alte `zielzeit` aus `klein` nach dem Neuladen kein später geöffnetes Fenster trifft. Die `HaltMarke` setzt der Kern selbst, weil er alle drei Quellen von `t_ende` kennt. TR-nachweis-003 und TR-nachweis-004 stehen auf 🟡.

#### R2 — `KernEinstellungen` ohne Definition (mittel)

I1 hängt beide Schalter an `KernEinstellungen`, aber keine ADR definiert die Klasse, und `Kern._init` (ADR-0001 Z.279 bis Z.280) nimmt sie nicht entgegen. Fachsysteme sollen die Schalter „per `KernEinstellungen`“ erhalten (ADR-0005 Z.414), ohne dass ein Weg genannt ist. Vorschlag für ADR-0001 Key Interfaces:

```gdscript
## src/kern/kern_einstellungen.gd
class_name KernEinstellungen extends RefCounted
var testbau: bool = false   # nur das Testgerüst setzt true (ADR-0008 §6)
var messbau: bool = false   # Host aus dem Feature-Tag messbau (ADR-0003 §1)

func _init(uhr: UhrPort, scheiben: ScheibenPort, speicher: SpeicherPort, regeln: Regeldaten,
		hausfarben: HausfarbenLeser, einstellungen: KernEinstellungen) -> void
```

Dazu ein Satz in ADR-0001 Entscheidung 1: „Sind `testbau` und `messbau` zugleich gesetzt, ist das ein Programmfehler, und der Start scheitert. Fachsysteme erhalten dieselbe Instanz im Konstruktor vom Host bzw. Testgerüst und lesen sie nur.“ Nicht blockierend, weil die Lücke ein Parameter ist; im Freigabe-Zug von ADR-0001 beheben.

> **Erledigt 2026-12-11.** `KernEinstellungen` steht in ADR-0001 Key Interfaces (`src/kern/kern_einstellungen.gd`) und ist letzter Parameter von `Kern._init`; die Regel „beide zugleich: Start scheitert“ und die Übergabe an die Fachsysteme stehen in ADR-0001 Entscheidung 1, nachgezogen in ADR-0003 §2, ADR-0005 Implementation Guidelines und ADR-0008 Abschnitt 3.

#### R3 — Web-Testbau und Golden-Run im Browser (mittel)

Spielstand AC-38 (`design/gdd/spielstand.md` Z.460) verlangt einen „Web-Testbau“, der `ST` über einen Test-Seam mit der Fake-Uhr baut. Der Golden-Run läuft im Browser gegen einen eigenen Web-Build (ADR-0008 Z.142 bis Z.150). Nach I1 übergibt der Host `testbau` immer als `false` (ADR-0003 Z.88, ADR-0008 Z.154); welcher Code in einem Web-Testbau `true` setzt, sagt keine ADR. Vorschlag für ADR-0008 §6 und ADR-0003 §1: „Für Web-Testbauten (Spielstand AC-38) gibt es ein drittes Web-Export-Preset mit dem Feature-Tag `testbau`. Seine Hauptszene ist eine Testgerüst-Szene unter `tests/web/`, nicht `Host`; sie erzeugt den Kern selbst mit `testbau = true`. Der Golden-Run im Browser nutzt dieses Preset ohne Seams, oder er läuft im Spieler-Preset, wenn er keinen Seam braucht.“ Termin: vor der ersten Story des Spielstands.

> **Nicht bearbeitet (2026-12-11).** R3 wird vor der ersten Story des Spielstands entschieden; die Behebung vom 2026-12-11 lässt es offen.
>
> **Behoben (2026-12-12).** Vorschlag übernommen: drittes Web-Export-Preset `testbau` mit Testgerüst-Szene unter `tests/web/` (ADR-0003 §1, ADR-0008 §6, ADR-0002 Testskizze, Control Manifest).

#### R4 — Messbau-Steuerung und Sonden außerhalb des Kerns (niedrig)

ADR-0008 Z.158 nimmt „die Messbau-Steuerung“ vom Scan aus, ohne Klasse oder Pfad; der Scan braucht aber einen festen Pfad. ADR-0008 Z.177 hängt alle Sonden an `KernEinstellungen.messbau`, doch die Speicher-Sonde (Z.180, Host-Seite über `JavaScriptBridge`) und die Antwortzeit-Sonde (Z.181, Darstellung) liegen außerhalb des Kerns. Außerdem ist offen, ob das Testgerüst für Headless-Laufzeiten (Z.183) `messbau` setzen darf. Vorschlag: „Die Messbau-Steuerung ist `src/host/messbau_steuerung.gd`; der Host erzeugt sie nur bei `OS.has_feature("messbau")`. Sie hält die Sonden außerhalb des Kerns und ruft `KarteSeams.zeichnen_erzwingen`. Der Scan nimmt genau diesen Pfad aus. Das Testgerüst darf `messbau` nur mit `testbau = false` setzen.“

> **Erledigt 2026-12-11.** Klasse `MessbauSteuerung` in `src/host/messbau_steuerung.gd`, nur bei `OS.has_feature("messbau")` vom Host erzeugt (ADR-0003 §1, Key Interfaces); der Scan nimmt genau diesen Pfad aus (ADR-0008 Abschnitt 6); Sonden außerhalb des Kerns hängen an der Steuerung statt am Schalter, das Testgerüst setzt `messbau` nur mit `testbau = false` (ADR-0008 Abschnitt 7); ADR-0007 §5 nennt den Pfad.

#### R5 — Nutzer des `LesesichtRegister` (niedrig)

ADR-0005 Z.120 nennt als Nutzer nur `startzustand_anlegen`, `nach_laden_ableiten` und `messwerte_lesen`. Mitten in der Scheibe lesen aber auch der KI-Zug (Z.221), die Invarianten nach jedem Ereignis im Testbau (Z.280, Z.286) und die lesenden Matrix-Aufrufe (Z.267 bis Z.270). Vorschlag: „Nutzer sind unter anderem …; jeder Leser innerhalb der Rechnung eines Verlaufs, auch die KI und die Invarianten, liest über das Register dieses Verlaufs.“

> **Erledigt 2026-12-11.** ADR-0005 Abschnitt 3 nennt jetzt auch den KI-Zug, die Invarianten im Testbau, die lesenden Matrix-Aufrufe und die Port-Aufrufe des Nachweises, mit dem Satz zum Register des jeweiligen Verlaufs.

#### R6 — Folgepunkte zu I5 (niedrig)

- **Begriff.** ADR-0006 Z.114 spricht von einem „Zähler für Laufnummern“. „Laufnummer“ ist im Kern schon die Nummer im Bereich einer `quelle` (Simulationskern Regel 16, Z.64; AC-56, Z.603). Vorschlag: „Zähler für Anforderungsnummern“.
- **Gründung.** Der Zähler „beginnt nach jedem Laden neu“ (ADR-0006 Z.114); was bei `welt_gruenden` gilt, das die Prognose verwirft (ADR-0001 Z.249), steht nicht da. Bliebe die Oberfläche über die Gründung offen und begänne der Zähler neu, wären alle neuen Nummern kleiner als ihre letzte und würden nie angezeigt. Vorschlag: „Der Zähler läuft über die ganze Sitzung weiter, auch über `welt_gruenden`; nur ein Neuladen beginnt bei 1.“
- **Gegenstück in ADR-0007.** Die Regel „Nummer ≥ letzte ist aktuell“ (ADR-0006 Z.119) ist eine Regel der Darstellung, ADR-0007 nennt sie nicht. Vorschlag: eine Zeile in den Implementation Guidelines von ADR-0007 mit Verweis auf ADR-0006 §2.

> **Erledigt 2026-12-11.** ADR-0006 §2 spricht vom „Zähler für Anforderungsnummern“; der Zähler läuft über `welt_gruenden` weiter, nur ein Neuladen der Seite beginnt bei 1. Die Regel „Nummer ≥ letzte ist aktuell“ steht als Zeile in den Implementation Guidelines von ADR-0007.

#### R7 — Wortlaut (niedrig)

- ADR-0001 Z.210: „Dieses Register erwartet `messwerte_lesen(…)`“ ist verdreht; richtig ist „`messwerte_lesen(sichten: LesesichtRegister, t_s)` erwartet dieses Register“.
- ADR-0006 Z.144: Platzhalter `messwerte_lesen(…, t_ende)` durch den Aufruf aus R1 (d) ersetzen.
- ADR-0001 Z.304 nennt weiter den Typ `Snapshot`, den keine ADR definiert (ebenso ADR-0007 Z.220). Für I3 ist das ohne Belang, für I7 und das Control Manifest sollte ADR-0007 ihn in den Key Interfaces festlegen.
- I7 wächst: ADR-0001 Z.315 nennt `FensterGrenzePort`, dessen Signatur nur in ADR-0006 steht. Wird R1 umgesetzt, gehört die Port-Klasse samt Signaturen nach ADR-0001 Key Interfaces, weil der Kern sie definiert (Pfad `src/kern/ports/`); ADR-0006 verweist dann nur.

> **Erledigt 2026-12-11.** ADR-0001 Entscheidung 4 sagt jetzt „`messwerte_lesen(sichten: LesesichtRegister, t_s)` erwartet dieses Register“. ADR-0006 §3 nennt statt `(…, t_ende)` den Aufruf `kontrolle_am_halt(t_z, ohne_eingriff, t_ende, fork.register)`. `Snapshot` steht als schmale Klasse in ADR-0007 Key Interfaces, ADR-0001 verweist darauf. Die Port-Klasse steht in ADR-0001 Key Interfaces; für `NachweisPort` wächst I7 damit nicht. Befund I7 selbst ist nicht geändert.

### GDD-Abgleich

- **Entscheidungs-Oberfläche Regel 15** passt: Die GDD kennt keine Nummern; der Sonderfall „Katalog neu lesen“ mit gleicher gefilterter Liste ist in ADR-0006 Z.113 und Z.117 gleich gefasst.
- **Spielstand** passt zu I4 (Regel 1, Edge Cases „neue Welt angelegt“ und „ersetzt“). AC-38 betrifft R3.
- **Simulationskern Regel 17** stützt die Form (b) und die Reihenfolge in R1; ihr Satz „Bis dahin rechnet der Kern nicht“ macht `zielzeit_bestaetigt` vor dem Rechnen ohne Wartezeit möglich.
- **Test-Messung** (Edge Case „neue Welt“, AC-18, AC-27) und **Zeitraffer Regel 18** passen zu I4.
- Keine GDD muss wegen der Korrekturen geändert werden; keine GDD-Revisionsvermerke.

### Engine

`@abstract` steht bei der neuen Port-Klasse in eigener Zeile vor `class_name`, abstrakte Methoden ohne Rumpf; das entspricht `current-best-practices.md` Z.32 bis Z.39 und ADR-0005 Z.406. Keine neue Engine-API, keine veraltete API. E8 in ADR-0002 (Z.291, Z.322) bleibt offen.

### Rückverfolgung nach dem Re-Review

| Status | Review 2026-12-11 | nach Re-Review (Stand 24e22d57) |
|---|---|---|
| 🟡 Gedeckt (Proposed) | 195 | 198 |
| 🟡 Vertrag (Proposed) | 16 | 16 |
| ⚠️ Teilweise | 16 | 13 |
| ❌ Geplant (spätere ADR) | 15 | 15 |
| **Summe aktiv** | **242** | **242** |

- **Auf 🟡:** TR-zeitraffer-007 und TR-messung-004 (I4 behoben; K2 bleibt bekannte Lücke für L4 bis L6), TR-oberflaeche-005 (I5 behoben).
- **Bleiben ⚠️ mit neuem Grund:** TR-nachweis-003 (Lesen an `t_z` und am Halt ohne Aufrufweg, R1 c und d), TR-nachweis-004 (Zielzeit erreicht den Nachweis nicht, Empfang von `kommando_angenommen` ohne Signatur, R1 a und b).
- **Gedeckt insgesamt:** 214 von 242 (88 %), davon 0 durch Accepted-ADRs.
- Die Registry bleibt unverändert, weil sich kein Anforderungstext geändert hat (Phase 8 verlangt eine Registry-Änderung nur bei neuem oder geändertem Wortlaut). Die Matrix ist nachgezogen.

### Gesamturteil

**CONCERNS bleibt.** I1, I3, I4 und I5 sind behoben, I2 teilweise. Die Korrekturen sind sorgfältig und untereinander widerspruchsfrei; die neue Lücke R1 liegt darin, dass der Port nur den Teil des Wegs Kern → Nachweis festlegt, den I2 benannt hat, während der Nachweis für die Grenze, das Lesen an `t_z` und am Halt sowie die Annahme weitere Eingänge braucht. R1 ist mit einer Port-Erweiterung und zwei Feldern in `LadeErgebnis` zu schließen; ein weiterer Review-Lauf ist dafür nicht nötig, wenn die Signaturen aus R1 übernommen werden.

### Freigabefähigkeit je ADR

| ADR | Urteil | Nötig vor bzw. mit der Freigabe |
|---|---|---|
| ADR-0001 Simulationskern | **noch nicht freigabefähig** | R1 (Port-Klasse, Aufrufreihenfolge, Zielzeit, `KontrollAuftrag`), im selben Zug R2, R7 |
| ADR-0002 Spielstand | **noch nicht freigabefähig**, eine Kleinigkeit | R1 b: `LadeErgebnis.zuletzt_aktiv` und `.zielzeit`, in §9 genannt; empfohlen im selben Zug E7, E8, V10 |
| ADR-0003 Host | **freigabefähig** | mit R1 die Anmeldung umbenennen (Z.97); R3 bis zur ersten Spielstand-Story |
| ADR-0004 Regeldaten | **freigabefähig** | keiner |
| ADR-0005 Modulvertrag | **freigabefähig** | mit R1 die Zeile Nachweis (Z.224) angleichen; R5 empfohlen |
| ADR-0006 Prognose/Nachweis | **noch nicht freigabefähig** | R1; im selben Zug R6, R7 |
| ADR-0007 Darstellung | **freigabefähig** | R6 (Zeile zur Anforderungsnummer) empfohlen |
| ADR-0008 Test und Messung | **freigabefähig** | R3 und R4 empfohlen; R3 vor der ersten Spielstand-Story |

Empfohlen bleibt die gemeinsame Freigabe aller acht ADRs in einer Runde, nachdem R1 in ADR-0001, ADR-0002 und ADR-0006 übernommen ist.
