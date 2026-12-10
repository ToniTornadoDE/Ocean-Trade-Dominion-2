# Architektur-Review 2026-12-10

> Dritter Lauf von `/architecture-review` (Modus full). Anlass ist der Gate-Check Technical Setup → Pre-Production vom 2026-12-10 mit dem Verdikt FAIL (`production/gate-checks/gate-check-pre-production-2026-12-10.md`). Der Nutzer will nach diesem Review alle acht ADRs freigeben: ADR-0001, ADR-0003 und ADR-0006 mit der Revisionsklausel „Messung an Prüfpunkt A“, ADR-0002 mit der Klausel „WebKit-Rollback-Test“. Dieser Bericht gibt je ADR eine Empfehlung. Er ändert keinen ADR-Status und keinen ADR-Inhalt.

Mode: full
Workflow: standard
Workflow-Overrides: Simulationskern, Prognose und Nachweis auf full
Engine: Godot 4.7.2 (GDScript, Web-Export, Compatibility, `thread_support=false`)
Stand: Commit 307bee27
GDDs Reviewed: 20 Approved-MVP-GDDs; direkt gelesen wurden die Änderungen seit a4ba1a0c in 13 GDDs (Spielstand vollständig in Regeln 4, 5, 15 bis 18, Edge Cases, Fixtures und AC; die übrigen zwölf über die Diffs)
ADRs Reviewed: 8 (ADR-0001 bis ADR-0008, alle Proposed)

Freshness check gegen den Bericht vom 2026-12-07 (Mode full, Workflow standard, deckt also diesen Lauf ab): ADR-0002, ADR-0007, ADR-0008, 13 GDDs, `tr-registry.yaml`, `architecture.md` und `tr-baseline-vorlaeufig.md` CHANGED. Weil Registry und `architecture.md` geändert sind, läuft die Review vollständig. Kein `UNRESOLVED`, kein `GONE`. `docs/consistency-failures.md` existiert nicht und ist nicht gestempelt.

Reviewed-Content-Hash: docs/architecture/adr-0001-simulationskern.md 8d75f1a7dea95e8f31b6e87240911edc4424d6c5
Reviewed-Content-Hash: docs/architecture/adr-0002-spielstand-und-speicher-port.md 1f3f3bf7d13b212fef3c6fe262cd2aa6929a857a
Reviewed-Content-Hash: docs/architecture/adr-0003-host-hauptschleife-web-plattform.md eb2fe339ce9e64ffaea6bd0997f672df59d6552b
Reviewed-Content-Hash: docs/architecture/adr-0004-regeldaten-weltdaten-datenformat.md 6d9325e72ea9ad9584f8be35bd89ea1822064859
Reviewed-Content-Hash: docs/architecture/adr-0005-fachsystem-modulvertrag.md 0d76cfb269fa8a53316827c282b708afcbacb33b
Reviewed-Content-Hash: docs/architecture/adr-0006-prognose-nachweis-pipeline.md 75dd9997cc1a42cf57dd0a9e20664ef0a8d78963
Reviewed-Content-Hash: docs/architecture/adr-0007-darstellung-lesesichten-ereignisstrom.md 8639ba69a0b7e8a7c3c868377375721008127ff5
Reviewed-Content-Hash: docs/architecture/adr-0008-test-und-messinfrastruktur.md 7cafd16bfc20e26ff81677b9c06dc5b1eceba0a3
Reviewed-Content-Hash: design/gdd/brennpunkte-und-massnahmen.md cd767c6efcd07575e2e92b0c8b986e25c2d09534
Reviewed-Content-Hash: design/gdd/einstieg.md 2c866733d849bad6442a2b9bb25f1964eda781c9
Reviewed-Content-Hash: design/gdd/engpass-und-grundsaetze.md 2361301c9b26ab897815d88d0aa69f90966d238b
Reviewed-Content-Hash: design/gdd/entscheidungs-oberflaeche.md 1a06ca63b84a384afe106518715185599ac33b50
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
Reviewed-Content-Hash: design/gdd/simulationskern.md e179f276c8c11b567fcb246676a6c97162c4bbc0
Reviewed-Content-Hash: design/gdd/spielstand.md 920ac94ca03fe0be94f7891a81cc33fb730330ea
Reviewed-Content-Hash: design/gdd/systems-index.md 2cbafbca24bdddc09eb909d3dd3f6ada480cc1de
Reviewed-Content-Hash: design/gdd/test-messung.md 3871dba78946eb869d6859fb7630a87f36c657be
Reviewed-Content-Hash: design/gdd/weltdaten.md d8015b1fa331dc67452ea4367bfff523272430af
Reviewed-Content-Hash: design/gdd/wirtschaft-und-abrechnung.md 54af76a9830ae5dea1716235a74419236844d89b
Reviewed-Content-Hash: design/gdd/zeitraffer-rueckkehr-logbuch.md a29d6216b15b4149b06f326eeb902f34025c4ab4
Reviewed-Content-Hash: docs/architecture/tr-registry.yaml 2a18c674ed229509d331fff9835379047810da73
Reviewed-Content-Hash: docs/architecture/tr-baseline-vorlaeufig.md 537622634f2d97dbc19c447f802bca9bfbf51628
Reviewed-Content-Hash: docs/architecture/architecture.md b6fcd5b404023a922fb40e6f5dc59894e292ed8a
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

---

## Verdikt: CONCERNS

Es gibt keinen Widerspruch zwischen ADRs, keinen Zyklus, keine veraltete Engine-API und keine Lücke ohne ADR. Das Verdikt bleibt CONCERNS, aus drei Gründen:

1. **Alle 241 aktiven Anforderungen ruhen auf Proposed-ADRs.** Das begrenzt das Verdikt auf CONCERNS, bis die Freigaben erfolgt sind.
2. **Eine neue Integrationslücke:** Keine ADR sagt, über welchen Port der Spielstand die Geräteuhr liest. Das betrifft das neue Kopffeld Sicherungszeit und die schon bestehende Formel `platz_faellig` (Befund I1).
3. **23 Anforderungen sind teilweise gedeckt** (bisher 21; neu TR-spielstand-002 und TR-spielstand-013).

**Empfehlung für die Freigabe:** Freigabefähig sind ADR-0005 und ADR-0008. Mit Klausel freigabefähig sind ADR-0001 und ADR-0003, sobald der Uhrweg (I1) entschieden ist. ADR-0002, ADR-0004, ADR-0006 und ADR-0007 sind noch nicht freigabefähig, weil `architecture.md` für sie offene Fragen mit dem Termin „vor ADR-XXXX Accepted“ führt. Eine Revisionsklausel deckt eine offene Messung, aber keine offene Schnittstelle. Die Einzelheiten stehen im Abschnitt „Empfehlung je ADR“.

## Empfehlung je ADR

| ADR | Empfehlung | Grund | Nötiger Schritt vor der Freigabe |
|---|---|---|---|
| ADR-0001 Simulationskern | **freigabefähig mit Klausel** „Messung an Prüfpunkt A“ | Keine offene Schnittstelle in der ADR selbst. Die Messungen (D5, Dauerlast, Prognose-Laufzeit) trägt die Klausel. | (1) Uhrweg I1 entscheiden; bei Weg (a) die Zeile `UhrPort` der Port-Tabelle (Z.111) um den Spielstand ergänzen. (2) Statusblock (Z.7: „Bleibt Proposed bis Prüfpunkt A“) durch die Revisionsklausel ersetzen. (3) E1 in derselben Bearbeitung berichtigen: Z.59 und Z.334 „(4.5+)“ → „(4.7)“. |
| ADR-0002 Spielstand und Speicher-Port | **noch nicht freigabefähig** | Die Klausel „WebKit-Rollback-Test“ passt: Der Statusblock erlaubt Accepted bei ausdrücklicher Risikoannahme durch den Nutzer (Bedingung 2). Offen sind aber Teile der Signaturen von `SpeicherPort`, und `architecture.md` setzt zwei davon ausdrücklich auf „vor ADR-0002 Accepted“. | (1) Uhrweg I1 in §1 und Key Interfaces festlegen (wer setzt `PlatzKopf.sicherungszeit`, woher kommt `t_uhr` für `platz_faellig`, woher das lokale Datum des Dateinamens). (2) Schnittstelle der eigenen Abschnitte `einstieg`, `logbuch`, `messung` (ADR-0005 offene Frage 1). (3) Gründungsweg im `SpeicherPort` (TR-identitaet-007). (4) Ladeergebnis, wenn das Beanspruchen der Generation bei geöffneter Datenbank aus anderem Grund scheitert (§9). (5) Träger der Meldung „Einträge fehlen“ über das Neuladen nach gescheitertem Ersetzen (I2). Danach Freigabe mit Klausel „WebKit-Rollback-Test“ als Risikoannahme nach Bedingung 2. |
| ADR-0003 Host, Hauptschleife, Web-Plattform | **freigabefähig mit Klausel** „Messung an Prüfpunkt A“ | Die Dauerlast und die mit „zu prüfen“ markierten Web-Verhalten (E4, E5) sind Messungen und haben Rückfallregeln. Keine offene Schnittstelle. | (1) Bei Weg (a) für I1 in §3 ergänzen, dass der Host `HostUhr` auch in den Spielstand injiziert. (2) Statusblock (Z.9: „Die mit ‚zu prüfen‘ markierten Punkte … müssen bis dahin geklärt sein“) in die Klausel umschreiben: Die Punkte werden an Prüfpunkt A gemessen; eine Abweichung ohne passende Rückfallregel löst Superseded aus. |
| ADR-0004 Regeldaten, Weltdaten, Datenformat | **noch nicht freigabefähig** | `architecture.md` führt „Quelle von `hausfarbe_hex` für `identitaet_lesen()`“ mit dem Termin „vor ADR-0004 Accepted“. Die Antwort ändert die Leser-Übergabe in §4. | Quelle von `hausfarbe_hex` entscheiden. Empfehlung: Die Lesesicht `identitaet` liefert nur die Farbkennung; die Darstellung wandelt sie über ihren eigenen Leser `Darstellung` in den Hex-Wert. So bleibt der Kern frei von Darstellungsdaten, und §4 ändert sich nicht. Das braucht eine kleine Folgeänderung an Reederei-Identität Regel 10. Die Alternative ist, den Leser `Darstellung` an den Kern zu übergeben (Änderung in §4). |
| ADR-0005 Fachsystem-Modulvertrag | **freigabefähig** | Die Phase des KI-Zugs wird laut `architecture.md` mit der Freigabe fest. Die offenen Fragen 1 und 3 gehören nach ADR-0002 bzw. ADR-0004; Frage 2 hat den Termin „vor `/create-epics` der Presentation-Schicht“; Frage 4 ist beantwortet. | Keiner. Zusammen mit oder nach ADR-0004 freigeben (Abhängigkeit). Wird I1 oder `hausfarbe_hex` so entschieden, dass sich der Vertrag der Lesesicht `identitaet` ändert, die Zeile in §7 nachziehen. |
| ADR-0006 Prognose- und Nachweis-Pipeline | **noch nicht freigabefähig** | `architecture.md` führt den Steuerweg der Prognose aus der Oberfläche (TR-oberflaeche-005) mit „vor ADR-0006 Accepted“. Die ADR ist seit dem letzten Review unverändert. Zwei Zeilen der Tabelle (Z.212, Z.219) sagen selbst „noch nicht geregelt“ (TR-nachweis-003, -004). | (1) Port für Öffnen, Schließen, Wahl und „Katalog neu lesen“ festlegen. (2) Messen am Zwischenstand `t_z` mit Halt auf der Sekundengrenze und Sichern des Hauptwerts mitten im Nachholen regeln oder ausdrücklich einer Story zuweisen. Danach Freigabe mit Klausel „Messung an Prüfpunkt A“. Die Zeile „Regeldaten-Deploy (W15)“ in `architecture.md` ist erledigt (ADR-0006 Z.133) und kann gestrichen werden. |
| ADR-0007 Darstellung, Lesesichten, Ereignisstrom | **noch nicht freigabefähig** | `architecture.md` führt zwei Punkte mit „vor ADR-0007 Accepted“: Inhalt des Ereignisstroms (KI-Kommandos, Spielerkommandos, Belegung der 6 Werte) und erzwungenes Zeichnen für Schiffe AC-62. Beide sind klein; für die Belegung liegt ein Vorschlag in §3 vor. | Einer von zwei Wegen: (a) Beide Punkte jetzt entscheiden: Belegung der 6 Werte wie im Vorschlag §3; im Strom stehen Ereignisse und nur die KI-Kommandos `linie_kaufen` und `region_erschliessen` (Wert 1 = Kommando-ID); AC-62 über einen Test-Seam `zeichnen_erzwingen` nur im Testbau (ADR-0008 §4). (b) Der Nutzer verlegt den Termin der beiden Zeilen ausdrücklich auf die Story des Zeitraffers bzw. der Karte; dann ist die ADR freigabefähig. Empfohlen ist (a), weil der Kern den Strom schreibt und die Belegung sonst erst mit einer Presentation-Story fest wird. |
| ADR-0008 Test- und Messinfrastruktur | **freigabefähig** | Punkte 1 bis 3 der Verification sind geprüft; 4 (Heap-Sonde) und 5 (Playwright-Chromium) haben Rückfallwege. | Keiner. Wortlaut nachziehen: „Auf GitHub ist die CI noch nicht gelaufen“ (Abschnitt 1) und „ungeprüft ist nur der erste CI-Lauf auf GitHub“ (Negative, Risks) sind überholt; der Gate-Check belegt Run 48635970499 grün. ADR-0008 hängt von ADR-0001, -0002 und -0003 ab; freigeben in derselben Runde wie diese. |

**Reihenfolge der Freigaben.** Die Abhängigkeiten verlangen: ADR-0001 → ADR-0004 → ADR-0002 → ADR-0005 → ADR-0003 → ADR-0006 → ADR-0007 → ADR-0008. ADR-0003, ADR-0006, ADR-0007 und ADR-0008 hängen von ADR-0002 ab. Werden sie vor ADR-0002 freigegeben, hängen Accepted-ADRs an einer Proposed-ADR; das ist zulässig, aber `/create-stories` prüft die Kette. Vorschlag: Zuerst I1 entscheiden und die kleinen Schritte schließen, dann alle acht in einer Runde freigeben.

## Neue Befunde

### I1 — Uhrweg des Spielstands (Integrationslücke zwischen ADR-0001, ADR-0002 und ADR-0003)

- **Stand:** Spielstand Regel 4 setzt seit dem 2026-12-09 die Sicherungszeit „in Unix-Sekunden nach der Geräteuhr“. ADR-0002 §7 übernimmt das wörtlich, nennt aber keinen Port. Schon vorher brauchte die Formel `platz_faellig` die Wanduhr `t_uhr` (Spielstand Z.113, Z.119, Edge Case Z.231, AC-08 mit Fake-Uhr `U`), und Regel 15 braucht das lokale Datum für den Dateinamen.
- **Was die ADRs sagen:** ADR-0001 führt `UhrPort` nur mit „hinein (Kern ruft)“ (Z.111). ADR-0003 §3 injiziert `HostUhr` nur in den Kern (Z.94). ADR-0002 bekommt `PlatzKopf` vom Kern (`platz_schreiben(abschnitte, kopf)`), sagt aber nicht, wer `sicherungszeit` darin setzt. Beim Ersetzen (Regel 17) läuft der Spielstand ohne Kern.
- **Folge:** Kein Widerspruch, aber eine Schnittstelle, die Programmierer erfinden müssten. Mit der Sicherungszeit wird sie bytewirksam: Sie steht im Platz und damit in `platz_st.bin`.
- **Lösungswege:**
  - **(a) Der Host injiziert dieselbe `HostUhr` auch in den Spielstand** (empfohlen). Der Spielstand rechnet `platz_faellig` und setzt die Sicherungszeit selbst; Tests nutzen die Fake-Uhr `U`, wie Spielstand AC-08 und die Fixture-Notiz Z.384 schon annehmen. Änderungen: ADR-0001 Port-Tabelle, ADR-0003 §3, ADR-0002 §1 und Key Interfaces. Das lokale Datum für den Dateinamen kommt über denselben Weg, zusammen mit der Zeitzone, die der Host schon liefert (TR-messung-002).
  - **(b) Der Kern setzt `PlatzKopf.sicherungszeit` aus seinem `UhrPort`.** Das deckt nur den Platzkopf. `platz_faellig` und der Dateiname blieben ohne Uhr.
- **Plausibilität:** Die Prüfung „Uhr unplausibel“ läuft im Kern beim Laden. Weg (a) umgeht sie nicht: Ein Platz wird nur auf Verlangen des Kerns geschrieben, also nach bestandener Prüfung. Springt die Uhr später, steht der Wert nur im Vergleich beim Import. Der Wertebereich von `t_uhr` (0 bis 2^33−1, Spielstand Z.119) sollte in ADR-0002 auch für die Sicherungszeit gelten; ein Wert außerhalb wird als 0 („unbekannt“) geschrieben.
- **Entscheidung:** Nutzer bzw. `technical-director` mit Bestätigung. Keine Routine; hier nur empfohlen.

### I2 — Meldung „Einträge fehlen“ über das Neuladen (ADR-0002)

Spielstand Edge Cases Z.253 bis Z.254 und AC-32 (Entscheidung SP-OQ-11 vom 2026-12-09): Scheitert das Ersetzen nach dem ersten Platz oder in der Journal-Transaktion, lädt das Spiel neu und meldet **danach**, dass Einträge fehlen. Diese Information muss das Neuladen überstehen. Der Store `klein` in ADR-0002 §2 kennt nur `generation`, `zuletzt_aktiv` und `zielzeit`. Möglich ist ein vierter Eintrag in `klein` (etwa `ersetzen_offen`, geschrieben vor dem ersten Platz und gelöscht nach der Journal-Transaktion) oder ein Merkmal, das der Lader aus dem Zustand ableitet. TR-spielstand-013 ist deshalb jetzt ⚠️ teilweise; der Registry-Text nennt die Meldung jetzt mit.

### Bytegleichheit mit Sicherungszeit (TR-spielstand-003, Spielstand Regel 5)

- Die Anforderung lautete „Bytegleicher Block für gleichen Zustand auf jedem Gerät“. Mit der Sicherungszeit aus der echten Uhr stimmt das für den Platz nicht mehr: Zwei Geräte mit gleichem Zustand bauen den Platz zu verschiedenen Zeiten. Generation und Sicherungsnummer unterschieden sich auch vorher schon; die Anforderung meinte die Kodierung.
- **Registry:** TR-spielstand-003 neu gefasst (`revised: "2026-12-10"`): bytegleich bei gleichem Zustand und gleichen Kopffeldern, einschließlich Sicherungszeit. Die Kodierung von Wertbaum und Abschnitten hängt nicht von Gerät oder Uhr ab.
- **GDD-Folgeänderung (nur gemeldet, keine GDD bearbeitet):** Spielstand Regel 5, letzter Satz („Derselbe Zustand ergibt so auf jedem Gerät einen bytegleichen Block“), sollte denselben Vorbehalt tragen. AC-38 prüft im Web-Build „der Block von `ST` gleicht `platz_st.bin` byteweise“. Das geht nur, wenn auch der Web-Build `ST` mit festem Uhrwert baut (Fake-Uhr per Test-Seam) oder der Vergleich die 8 Byte der Sicherungszeit ausnimmt. Die Story des Spielstands muss das festlegen.
- **Golden-Run:** keine Wirkung. Er vergleicht Prüfsumme und Fehlerzähler (ADR-0008 §5), nicht Platz-Bytes.

## Rückverfolgung: Zusammenfassung

| Status | 2026-12-07 | 2026-12-10 |
|---|---|---|
| 🟡 Gedeckt (Proposed) | 189 | 187 |
| 🟡 Vertrag (Proposed) | 16 | 16 |
| ⚠️ Teilweise | 21 | 23 |
| ❌ Geplant (spätere ADR) | 14 | 15 |
| ❌ Lücke ohne ADR | 0 | 0 |
| **Summe aktiv** | **240** | **241** |
| ✅ Accepted | 0 | 0 |
| entfallen | 1 | 1 |

- **Neu seit dem letzten Review (Nachtrag vom 2026-12-09, hiermit geprüft):** TR-oberflaeche-013 (Geräte-Speicher für Geräte-Einstellungen, EO Regel 24, AC-46). Wortlaut und Quellzeilen stimmen mit der GDD überein (EO Z.63, Regel 24, AC-46 Z.571). Status ❌ geplant im Web-Plattform-Bündel; ADR-0007 §8 hält die Vorgaben fest. Richtig eingeordnet.
- **Revisionen vom 2026-12-09, geprüft:** TR-spielstand-002 (elf Felder, 92 Byte) stimmt mit Spielstand Regel 4 und AC-03 überein. TR-karte-011 und TR-zeitraffer-011 (Quelle „Bewegung reduzieren“) stimmen mit EO Regeln 8 und 24 überein. Die nur verschobenen Zeilenverweise (Liniennetz, Wirtschaft, Spielstand) sind ohne `revised` geführt; das ist richtig, weil sich der Wortlaut nicht geändert hat. Stichproben (SP:391 = AC-02, SP:459 = AC-38) stimmen.
- **Geändert in diesem Lauf:**
  - TR-spielstand-002: 🟡 → ⚠️ (Quelle der Sicherungszeit offen, I1).
  - TR-spielstand-003: Wortlaut neu (siehe oben), bleibt 🟡.
  - TR-spielstand-013: Wortlaut um die Meldung nach dem Neuladen ergänzt (SP-OQ-11), 🟡 → ⚠️ (I2).
- **Keine weitere neue Anforderung aus den GDD-Änderungen.** Die übrigen Diffs der 13 GDDs sind UX-Nachzüge (Layout, Texte, Bewegungsdauern, `sichern_verzug_ms`, Bandvorrang, Sperren ohne Welt). Sie liegen in der Darstellung und sind von ADR-0007 strukturell gedeckt. `wartet_auf_sicherung` steht schon in ADR-0005; `sichern_verzug_ms` schon in ADR-0007 §2 und TR-oberflaeche-003.

Die vollständige Matrix steht in `docs/architecture/requirements-traceability.md`.

## Teilweise gedeckt (⚠️, 23)

Die 21 aus dem letzten Review gelten unverändert (Tabelle dort). Neu:

| Thema | TRs | Offen | Wo geführt |
|---|---|---|---|
| Uhrweg des Spielstands | TR-spielstand-002 | Port, über den der Spielstand Sicherungszeit, `t_uhr` und lokales Datum liest | dieser Bericht, I1; vor ADR-0002 Accepted |
| Meldung nach gescheitertem Ersetzen | TR-spielstand-013 | Träger der Meldung „Einträge fehlen“ über das Neuladen | dieser Bericht, I2; vor ADR-0002 Accepted |

Weiter nicht in `architecture.md` geführt sind TR-nachweis-003/-004, TR-schiffe-008, TR-karte-012, TR-identitaet-007, TR-messung-007, TR-messung-009 und TR-zeitraffer-004 (Vorschlag aus dem letzten Review, nicht umgesetzt), dazu jetzt I1 und I2.

## Konflikte zwischen ADRs

Keine. I1 ist eine fehlende Festlegung, kein Widerspruch: Keine ADR behauptet einen anderen Uhrweg für den Spielstand. Ports und Signaturen sind in allen ADRs gleich benannt. Die Ergänzung von ADR-0007 §8 (Geräte-Speicher getrennt von `SpeicherPort`) widerspricht ADR-0002 nicht; ADR-0002 §12 verbietet `localStorage` nur für Plätze, Journal und kleine Einträge.

**Abweichungen im Wortlaut (ohne Wirkung auf den Bau, nicht berichtigt):**

- **V4** — ADR-0008 sagt in Abschnitt 1, Negative und Risks, die CI sei auf GitHub noch nicht gelaufen. Laut Gate-Check lief sie grün (Run 48635970499).
- **V5** — `architecture.md`, Web-Plattform-Bündel: „Beide Punkte hat das Architektur-Review vom 2026-12-06 hier zugeordnet“. Es sind jetzt drei Punkte; der Geräte-Speicher kam am 2026-12-09 aus dem UX-Review.
- **V6** — `architecture.md`, Open Questions: Die Zeile „Regeldaten-Deploy verwirft offene Kontrollverläufe (W15) … vor ADR-0006 Accepted“ ist durch ADR-0006 Z.133 erledigt.
- **V7** — `architecture.md`, „Required ADRs“: Die Spalte „Bedingung für Accepted“ nennt für ADR-0001, -0003 und -0006 die Messung an Prüfpunkt A als Voraussetzung. Nach der Entscheidung vom 2026-12-10 wird daraus eine Revisionsklausel; die Spalte ist mit den Freigaben nachzuziehen.

## ADR-Abhängigkeiten

`.claude/scripts/adr-dep-graph.sh`: 8 ADRs, 17 Kanten, kein `CYCLE`, kein `NO_DEPS_SECTION`, kein `UNFILLED_DEPS`. Reihenfolge unverändert:

1. ADR-0001 Simulationskern (Foundation, keine Abhängigkeit)
2. ADR-0004 Regeldaten (braucht ADR-0001)
3. ADR-0002 Spielstand (braucht ADR-0001, ADR-0004)
4. ADR-0005 Modulvertrag (braucht ADR-0001, ADR-0004)
5. ADR-0003 Host (braucht ADR-0001, ADR-0002, ADR-0004)
6. ADR-0006 Prognose/Nachweis (braucht ADR-0001, ADR-0002)
7. ADR-0007 Darstellung (braucht ADR-0001, ADR-0002, ADR-0003, ADR-0005)
8. ADR-0008 Test (braucht ADR-0001, ADR-0002, ADR-0003)

⚠️ Alle Kanten zeigen auf Proposed-ADRs. Folgt der Nutzer den Empfehlungen oben, bleiben ADR-0002 und ADR-0004 bis zu ihren kleinen Schritten Proposed; ADR-0005, ADR-0003, ADR-0007 und ADR-0008 hingen dann an ihnen.

## Engine-Kompatibilität (Godot 4.7.2)

ADRs mit Abschnitt „Engine Compatibility“: 8 von 8. Alle nennen Godot 4.7.2. Keine veraltete API (`deprecated-apis.md`). Seit dem letzten Review ist keine neue Engine-API dazugekommen: ADR-0002 hat nur ein Kopffeld ergänzt, ADR-0007 §8 nur Vorgaben ohne API, ADR-0008 nur Prüfergebnisse.

- **E1 — offen, bestätigt.** ADR-0001 Z.59 („Packed-Array-Elementschreiben ohne Setter (4.5+)“) und Z.334 („Packed-Array-Setter-Änderung (4.5+)“) datieren die Änderung falsch. `breaking-changes.md` führt sie in der Tabelle „4.6 → 4.7“ (Z.18), ebenso `current-best-practices.md` Z.48 bis Z.50. Ohne Wirkung, weil 4.7.2 gepinnt ist und die Gegenmaßnahme (keine Setter-Logik in Zustandsfeldern, ADR-0005) versionsunabhängig ist. Kein Blocker; berichtigen in derselben Bearbeitung, die den Status von ADR-0001 setzt.
- **E2, E3** (Zahlenwerte der Geräte-IDs, Fokus-Signaturen in ADR-0007): weiter `unverified`.
- **E4, E5** (Web-Verhalten von `Engine.max_fps`, `PackedByteArray`-Übergabe, Base64, `JSON.parse`): weiter „zu prüfen“ mit Rückfallregeln; von der Klausel für ADR-0003 bzw. vom Prüftest in ADR-0002 getragen.
- **E6** (COOP/COEP bei Godots PWA-Option): weiter für die spätere PWA-ADR.
- **Neu bestätigt (ADR-0008):** `mock()` direkt auf eine `@abstract`-Basisklasse scheitert mit Parse Error; Fakes als konkrete Unterklassen gehen. Das passt zu ADR-0001 und ADR-0002, die Ports als `@abstract` definieren und Fakes als Unterklassen vorsehen.

### Engine Specialist Findings

- Der Geräte-Speicher für „Bewegung reduzieren“ (ADR-0007 §8) ist zu Recht vom `SpeicherPort` getrennt. Für das Web-Plattform-Bündel: `user://` ist im Web für den Spielstand wegen fehlender Bestätigung verboten (ADR-0002 §12); für eine Geräte-Einstellung, die beim Scheitern nur bis zum Neuladen gilt, wäre `user://` oder `localStorage` über `JavaScriptBridge` vertretbar. Das Bündel muss das ausdrücklich begründen (Quelle: ADR-0002 §12, `modules/web-export.md`; Verhalten von `localStorage` in der Home-Screen-App: `unverified`).
- Kein Anti-Muster in den Ergänzungen: Die Sicherungszeit ist ein int64 im Puffer und geht nicht als JS-Zahl über die Brücke (ADR-0002 §5).

**GDD-Revisionsvermerke (Phase 5b):** keine. Keine HIGH-RISK-Engine-Feststellung widerspricht einer GDD-Annahme. Die Folgeänderung an Spielstand Regel 5 (oben) ist ein Wortlautvorbehalt aus einer Nutzerentscheidung, keine Engine-Abweichung; die Systemübersicht bleibt deshalb unverändert.

## Abdeckung von `architecture.md`

- Zahlen stimmen (228 + 14 = 242 IDs, 1 entfallen, 241 aktiv), ebenso mit Registry und Matrix.
- Alle 20 MVP-Systeme stehen in Schichtenkarte und Module Ownership; keine verwaiste Architektur.
- Nachzutragen: I1 und I2 in Open Questions mit „vor ADR-0002 Accepted“; V5 bis V7; die acht schon im letzten Review genannten Teil-Lücken.

## Was vor Accepted noch fehlt: Stand gegenüber dem 2026-12-07

| Punkt aus dem letzten Review | Stand 2026-12-10 | Vor der Freigabe von |
|---|---|---|
| 1a Schnittstelle der eigenen Abschnitte (ADR-0005 offene Frage 1) | offen | ADR-0002 |
| 1b Gründungsweg im `SpeicherPort` (TR-identitaet-007) | offen | ADR-0002 |
| 1c Generation scheitert bei geöffneter Datenbank aus anderem Grund | offen | ADR-0002 |
| 1d WebKit-Rollback-Test | offen; trägt die Klausel (Risikoannahme nach Bedingung 2 des Statusblocks) | — (Klausel) |
| 2a Steuerweg der Prognose aus der Oberfläche | offen; ADR-0006 unverändert | ADR-0006 |
| 2b TR-nachweis-003, -004 | offen | ADR-0006 (regeln oder ausdrücklich einer Story zuweisen) |
| 2c Prüfpunkt A | offen; trägt die Klausel | — (Klausel) |
| 3a Belegung der 6 Werte, KI-Kommandos im Strom | offen; Vorschlag in ADR-0007 §3 | ADR-0007 |
| 3b Erzwungenes Zeichnen für Schiffe AC-62 | offen | ADR-0007 |
| 4a `hausfarbe_hex` | offen | ADR-0004 |
| 4b Klasse-B-Werte des Nachweises zur Darstellung (TR-einstieg-009) | offen; Termin „vor `/create-epics` der Presentation-Schicht“ | — (kein Freigabe-Hindernis) |
| neu: I1 Uhrweg | offen | ADR-0001, ADR-0002, ADR-0003 |
| neu: I2 Meldung nach gescheitertem Ersetzen | offen | ADR-0002 |
| E1 | offen | mit der Freigabe von ADR-0001 berichtigen |
| V1 bis V3 (Wortlaut, letzter Review) | erledigt in a4ba1a0c | — |

Erledigt seit dem letzten Review ist keiner der vier Punkte. Erledigt sind die Prüfpunkte 1 bis 3 der Verification in ADR-0008 und die beiden UX-Dateien vor dem Gate.

## Vor dem Gate-Check

| Punkt | Stand |
|---|---|
| `tests/unit/`, `tests/integration/` | ✅ vorhanden (`tests/integration/` ohne Test) |
| `.github/workflows/tests.yml` | ✅ vorhanden, letzter Lauf grün |
| `design/accessibility-requirements.md` | ✅ vorhanden |
| `design/ux/interaction-patterns.md` | ✅ vorhanden |
| `docs/architecture/control-manifest.md` | ❌ fehlt; `/create-control-manifest` nach den ersten Accepted-ADRs |

## Routineentscheidungen dieses Laufs

- Der Lauf hat keine ADR bearbeitet. Die nötigen Schritte stehen oben; die Bearbeitung gehört zur Freigabe.
- TR-spielstand-003 und TR-spielstand-013 sind in der Registry neu gefasst (`revised: "2026-12-10"`); die IDs bleiben. Kein neuer TR, keiner entfallen.
- TR-spielstand-002 und TR-spielstand-013 sind in der Matrix auf ⚠️ gesetzt.
- Die Quellzeile der Matrix nennt jetzt diesen Bericht und Commit 307bee27. Die Nachträge vom 2026-12-09 sind damit geprüft.
- Die Matrix wird nicht als Anhang wiederholt; sie steht vollständig in `requirements-traceability.md`.
- `docs/consistency-failures.md` existiert nicht; es gibt keinen 🔴-Konflikt, der einzutragen wäre.
- Die Systemübersicht ist unverändert (keine GDD-Revisionsvermerke).

## Nächste Schritte

1. I1 (Uhrweg) entscheiden; empfohlen ist Weg (a).
2. Die kleinen Schritte für ADR-0002, ADR-0004, ADR-0006 und ADR-0007 schließen (Tabelle „Empfehlung je ADR“). Dazu je ADR eine Story-Zuweisung oder eine kurze Ergänzung in der ADR.
3. Alle acht ADRs in einer Runde in der Reihenfolge oben freigeben, mit den Klauseln des Nutzers, dem Umschreiben der Statusblöcke und E1.
4. `/create-control-manifest`, danach erneuter `/gate-check pre-production`.
5. Erneuter `/architecture-review` nach den ADR-Ergänzungen, wenn diese eine Signatur ändern (I1, Abschnittsschnittstelle, Steuerweg der Prognose).
