# Architektur-Review 2026-12-07

> Zweiter Lauf von `/architecture-review` (Modus full), nach den Ergänzungen der ADRs in 2c51ee1 und f0487e7. Der erste Lauf steht in `docs/architecture/architecture-review-2026-12-06.md`; dessen Statustabelle der Baseline-Widersprüche und die Auflösung der vier bekannten Widersprüche gelten weiter und werden hier nicht wiederholt.

Mode: full
Workflow: standard
Workflow-Overrides: Simulationskern, Prognose und Nachweis auf full
Engine: Godot 4.7.2 (GDScript, Web-Export, Compatibility, `thread_support=false`)
Stand: Commit f0487e7
GDDs Reviewed: 20 Approved-MVP-GDDs über `docs/architecture/tr-baseline-vorlaeufig.md`; direkt gelesen: die in 2c51ee1 und f0487e7 geänderten Stellen von `einstieg.md`, `reederei-identitaet.md`, `zeitraffer-rueckkehr-logbuch.md`, dazu `spielstand.md` (Edge Case „IndexedDB nicht verfügbar“, AC-34)
ADRs Reviewed: 8 (ADR-0001 bis ADR-0008, alle Proposed)

Freshness check gegen den Bericht vom 2026-12-06: alle acht ADRs, `architecture.md`, die Baseline, `project.yaml` und drei GDDs CHANGED. Weil nicht nur GDDs und ADRs geändert sind, läuft die Review vollständig. `docs/consistency-failures.md` existiert nicht und ist nicht gestempelt.

Reviewed-Content-Hash: docs/architecture/adr-0001-simulationskern.md 8d75f1a7dea95e8f31b6e87240911edc4424d6c5
Reviewed-Content-Hash: docs/architecture/adr-0002-spielstand-und-speicher-port.md d81bf5a83e71a73c32adbc4cddf8c425df6e9498
Reviewed-Content-Hash: docs/architecture/adr-0003-host-hauptschleife-web-plattform.md eb2fe339ce9e64ffaea6bd0997f672df59d6552b
Reviewed-Content-Hash: docs/architecture/adr-0004-regeldaten-weltdaten-datenformat.md 6d9325e72ea9ad9584f8be35bd89ea1822064859
Reviewed-Content-Hash: docs/architecture/adr-0005-fachsystem-modulvertrag.md 0d76cfb269fa8a53316827c282b708afcbacb33b
Reviewed-Content-Hash: docs/architecture/adr-0006-prognose-nachweis-pipeline.md 75dd9997cc1a42cf57dd0a9e20664ef0a8d78963
Reviewed-Content-Hash: docs/architecture/adr-0007-darstellung-lesesichten-ereignisstrom.md d1089a947abc7e599cb21dca2a3c57d54100f6c2
Reviewed-Content-Hash: docs/architecture/adr-0008-test-und-messinfrastruktur.md fea5d0cb9f3b3a50e942f13d0f08d67106f194e1
Reviewed-Content-Hash: design/gdd/brennpunkte-und-massnahmen.md 115e55c3b5c4241f257bd44bcd4d608c50bf89c8
Reviewed-Content-Hash: design/gdd/einstieg.md 8f8ca03b0f71022d6cd509891a37ce83bbda32da
Reviewed-Content-Hash: design/gdd/engpass-und-grundsaetze.md 50828adebd88b93e3b54ddd841c263a699d86b24
Reviewed-Content-Hash: design/gdd/entscheidungs-oberflaeche.md db887a710f23343a89c56734fb475a26341d4a98
Reviewed-Content-Hash: design/gdd/ereignisse.md 55f57091d9de6255add5ebd25c6919db3231f282
Reviewed-Content-Hash: design/gdd/fracht-und-nachfrage.md 46fcebb173c39902f0b517739c914f06afeb792d
Reviewed-Content-Hash: design/gdd/game-concept.md 521ba33e6053b01e8f88916385bb1698873b1b49
Reviewed-Content-Hash: design/gdd/gdd-cross-review-2026-11-21.md 8d285f31108a32e1949a18ababfa6df70f00b0ff
Reviewed-Content-Hash: design/gdd/investitionen-und-netzstile.md 9350cff86a3adc6d6d9f94d82342d7cc3432800c
Reviewed-Content-Hash: design/gdd/karte-und-netzdarstellung.md fd35d5fbf440af828a53695a70c68820666b6404
Reviewed-Content-Hash: design/gdd/ki-reederei.md 29fc9d48b47c55657a69abedb7dcc6e306ed2a2a
Reviewed-Content-Hash: design/gdd/liniennetz-und-takt.md 602360d7a6aa5ca6cec2549b420ba53b06736d4d
Reviewed-Content-Hash: design/gdd/nachweis.md d537bb25e9629c8d2fb2fe07d592e560105de562
Reviewed-Content-Hash: design/gdd/prognose.md 446b3b9e974068af6b36397e87ad20c9b2090d9c
Reviewed-Content-Hash: design/gdd/reederei-identitaet.md 3d1b5840a1ba7a7fd20d22b037baf03b03cb58c0
Reviewed-Content-Hash: design/gdd/schiffe-und-reisen.md 64d3797453082e803188149d1377d368b459b977
Reviewed-Content-Hash: design/gdd/simulationskern.md e179f276c8c11b567fcb246676a6c97162c4bbc0
Reviewed-Content-Hash: design/gdd/spielstand.md 7aaa50a369eb4705fa2100c9a161f5f58ff91979
Reviewed-Content-Hash: design/gdd/systems-index.md 2cbafbca24bdddc09eb909d3dd3f6ada480cc1de
Reviewed-Content-Hash: design/gdd/test-messung.md 3871dba78946eb869d6859fb7630a87f36c657be
Reviewed-Content-Hash: design/gdd/weltdaten.md d8015b1fa331dc67452ea4367bfff523272430af
Reviewed-Content-Hash: design/gdd/wirtschaft-und-abrechnung.md 6bd05906edc42c00d21c4c56a703b9d7b660d6f9
Reviewed-Content-Hash: design/gdd/zeitraffer-rueckkehr-logbuch.md 85d78e648160022bbe24965d0dc3a0b1d102ed9d
Reviewed-Content-Hash: docs/architecture/tr-registry.yaml a96112dae223df5fd2589ef62de06792045d60ce
Reviewed-Content-Hash: docs/architecture/tr-baseline-vorlaeufig.md 30883c63e5f71d2c193618a3aa8fc20b6fb730a5
Reviewed-Content-Hash: docs/architecture/architecture.md 9bc999b1269b5a68cf3a325bfda11c34ae97233a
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

Die Ergänzungen haben die Architektur deutlich geschlossen. Es bleibt CONCERNS, aus zwei Gründen:

1. **Alle 240 aktiven Anforderungen ruhen weiter auf Proposed-ADRs.** Das begrenzt das Verdikt. Kein Status wurde geändert. ADR-0001 und ADR-0006 warten auf Prüfpunkt A, ADR-0003 auf die Dauerlast an Prüfpunkt A, ADR-0002 auf den WebKit-Rollback-Test. ADR-0004, ADR-0005, ADR-0007 und ADR-0008 brauchen die Freigabe des Nutzers.
2. **21 Anforderungen sind teilweise gedeckt.** Jede offene Stelle hat jetzt einen Ort und einen Termin (`architecture.md` Open Questions oder offene Fragen der ADRs).

Es gibt keine Lücke ohne ADR mehr, keinen Konflikt zwischen ADRs, keinen Zyklus und keine veraltete Engine-API. Drei kleine Abweichungen im Wortlaut stehen unten.

## Rückverfolgung: Zusammenfassung

| Status | 2026-12-06 | 2026-12-07 |
|---|---|---|
| 🟡 Gedeckt (Proposed) | 170 | 189 |
| 🟡 Vertrag (Proposed) | 16 | 16 |
| ⚠️ Teilweise | 40 | 21 |
| ❌ Geplant (spätere ADR) | 12 | 14 |
| ❌ Lücke ohne ADR | 2 | 0 |
| **Summe aktiv** | **240** | **240** |
| ✅ Accepted | 0 | 0 |
| entfallen | 1 | 1 |

**Neu gedeckt (21):**

- Antwortbudget 100 ms auf Tippen, mit Sonde (ADR-0007 §5, ADR-0008 §7): TR-engpass-010, TR-fracht-011, TR-liniennetz-012, TR-wirtschaft-010, TR-schiffe-012, TR-brennpunkte-009.
- Überlauf je Sekunde nach t + 1 (ADR-0001 Entscheidung 1): TR-schiffe-006, TR-ereignisse-004.
- Inhalt des Ereignisstroms und `abonnieren(zeitraffer_us)` (ADR-0007 §3): TR-wirtschaft-009, TR-ereignisse-009, TR-zeitraffer-003, TR-zeitraffer-008.
- Lesewege in ADR-0005 §7: TR-investitionen-008 (`kauf_vorpruefen`), TR-nachweis-015 (Prognose-Ablage).
- ADR-0002: TR-einstieg-005 (IndexedDB fehlt, Schritt 2, `nicht_verfuegbar`), TR-einstieg-002 (L1 bis L10), TR-ki-007 und TR-messung-011 (§8, fehlender und zu neuer Abschnitt).
- ADR-0006 §2: TR-prognose-005 (Wartet nach Rückfall, Verwerfen beim Schließen).

**Neu geplant (2):** TR-einstieg-010 (Schriftskalierung) und TR-oberflaeche-011 (Querformat) stehen jetzt im Web-Plattform-Bündel (`architecture.md`, Später).

**Geänderter Anforderungstext (2).** TR-oberflaeche-005 und TR-einstieg-005 sind in der Baseline neu gefasst (2c51ee1, f0487e7). Die Registry übernimmt den neuen Wortlaut mit `revised: "2026-12-07"`; die IDs bleiben.

## Teilweise gedeckt (⚠️, 21)

Alle stehen mit Ort und Termin in `architecture.md` (Open Questions), in den offenen Fragen von ADR-0005 bzw. ADR-0007 oder als Messung in einer Story.

| Thema | TRs | Offen | Wo geführt |
|---|---|---|---|
| Schnittstelle der eigenen Abschnitte | TR-einstieg-006, TR-zeitraffer-007, TR-messung-003, TR-messung-004 | Methode, über die `einstieg`, `logbuch`, `messung` an den Spielstand gehen; `logbuch` bei neuer Welt | ADR-0005 offene Frage 1; `architecture.md`: vor ADR-0002 Accepted |
| Lesewege der Darstellung | TR-einstieg-009, TR-identitaet-003 | Klasse-B-Werte des Nachweises zum Einstieg; Quelle von `hausfarbe_hex` | ADR-0005 offene Fragen 2 und 3; `architecture.md` |
| Steuerweg der Prognose | TR-oberflaeche-005 | Port für Öffnen, Schließen, Wahl, „Katalog neu lesen“ | `architecture.md`: vor ADR-0006 Accepted |
| KI-Kommandos im Strom | TR-ki-011 | Ob und wofür | ADR-0007 §3 offene Fragen 2 und 3 |
| Nachweis-Rechnung | TR-nachweis-003, TR-nachweis-004 | Messen am Zwischenstand `t_z`, Halt auf Sekundengrenze; Sichern des Hauptwerts mitten im Nachholen | ADR-0006 Tabelle („noch nicht geregelt“) |
| Budgets | TR-fracht-010, TR-ereignisse-010, TR-wirtschaft-004, TR-messung-008 | Ereignisbudget je System, nachgeholte Stichtage, Teilen der Messung | Story-Messung (Nutzerentscheidung 2026-11-24) |
| Zeichnen | TR-schiffe-008, TR-karte-012 | Zeichentechnik für 150 Rümpfe mit höchstens 1 Draw-Call; stabile Zeichenordnung und Seam „Zeichenliste“ | Story der Karte |
| Einzelne | TR-einstieg-001, TR-identitaet-007, TR-messung-007, TR-messung-009, TR-zeitraffer-004 | Ladezeit auf Schichten verteilen; Gründungsweg im `SpeicherPort`; Zwischenablage und `LWME`-Kodierung; Build-Kennung im Export; Ganzzahl-Pflicht der Darstellung | Stories; „Build und Auslieferung“ |

Nicht in `architecture.md` geführt sind TR-nachweis-003/-004, TR-schiffe-008 (Zeichentechnik), TR-karte-012, TR-identitaet-007, TR-messung-007, TR-messung-009 und TR-zeitraffer-004. Vorschlag: beim nächsten Bearbeiten von `architecture.md` als Zeilen in Open Questions aufnehmen.

## Konflikte zwischen ADRs

Keine. Die Ports sind in allen ADRs gleich benannt; die neue Signatur `abonnieren(zeitraffer_us)` steht gleich in ADR-0001 (Port-Tabelle und Kurzsignatur) und ADR-0007 §3. Die Zählung der Zustände führt nur noch ADR-0001 (K4 aus dem ersten Lauf erledigt). K2 und K3 sind erledigt.

**Abweichungen im Wortlaut (neu, ohne Wirkung auf den Bau; mit dieser Review in den ADRs bereinigt, Status bleibt Proposed):**

- **V1 — ADR-0005 offene Frage 4 ist schon beantwortet.** ADR-0005 Z.521 fragt, ob die Lesewege aus §7 für den Matrix-Scan als erlaubt gelten. §8 „Erzwingung“ sagt seit f0487e7: Der Scan lässt sie zu, solange sie nur `Lesesicht`-Klassen nennen. Umgesetzt: Frage 4 ist als beantwortet markiert.
- **V2 — ADR-0006 nennt den Leseweg zur Prognose-Ablage noch offen.** Die Zeile „Prognose-Ablage beim Fertigstellen lesen“ (TR-nachweis-015) sagt „der Leseweg vom Nachweis zur Ablage ist hier noch nicht geregelt (Review: teilweise)“. ADR-0005 §7 regelt ihn jetzt (Zeile Nachweis). Umgesetzt: Die Zeile verweist auf ADR-0005 §7.
- **V3 — Schreibweg der eigenen Abschnitte verweist im Kreis.** ADR-0007 §2: „Den Schreibweg … legt ADR-0005 Abschnitt 7 fest; diese ADR regelt ihn nicht.“ ADR-0005 §7: „Über welche Schnittstelle … legen weder die GDDs noch ADR-0002 fest“ (offene Frage 1). `architecture.md` ordnet die Frage der Story des Spielstands zu, vor ADR-0002 Accepted. Das ist ein offener Punkt, kein Widerspruch; Umgesetzt: Der Satz in ADR-0007 §2 zeigt jetzt auf ADR-0005 offene Frage 1 und den Termin in `architecture.md`.

## Neue Regel „IndexedDB fehlt“ gegen Kern und Spielstand

Geprüft, weil f0487e7 eine Nutzerentscheidung in ADR-0002 und zwei GDDs trägt:

- ADR-0002 §9 Schritt 2: Laden endet mit L10 (`nicht_verfuegbar`), nichts wird geschrieben, Gründung nur im Arbeitsspeicher, Kern geht ohne Platzbestätigung nach Live.
- `spielstand.md` Edge Case Z.241 und AC-34: Kern lehnt jedes Kommando mit `nicht_gesichert` ab und rechnet weiter; „Speichern nicht möglich“ bleibt stehen.
- `simulationskern.md` Regel 11: Scheitert das Schreiben, wird das Kommando mit `nicht_gesichert` abgelehnt und wirkt nicht.

Die drei Stellen passen zusammen. Die Gründung ist kein Kommando, sondern Startzustand; sie läuft deshalb auch ohne Speicher. Eine Folge sollte die Story des Spielstands festhalten: Jeder Sicherungspunkt scheitert sofort, und der Kern darf dabei nicht nach Pausiert gehen („Sichern hängt“ gilt nur bei ausbleibender Bestätigung, nicht bei sofortigem Scheitern). Das ist in Kern Regel 11 so angelegt, aber nicht für den Dauerfall L10 ausgesprochen.

## ADR-Abhängigkeiten

`.claude/scripts/adr-dep-graph.sh`: 8 ADRs, 17 Kanten, kein Zyklus, keine fehlende oder unausgefüllte Abhängigkeit. Reihenfolge unverändert: ADR-0001, ADR-0004, ADR-0002, ADR-0005, ADR-0003, ADR-0006, ADR-0007, ADR-0008. Alle Kanten zeigen auf Proposed-ADRs; die Wurzel ADR-0001 wird erst an Prüfpunkt A Accepted (bekannte Reihenfolge, Nutzerentscheidung vom 2026-11-23).

## Engine-Kompatibilität (Godot 4.7.2)

Die Ergänzungen führen keine neue Engine-API ein; kein Feld „Post-Cutoff APIs Used“ oder „Engine“ wurde geändert. Die Befunde E1 bis E6 des ersten Laufs gelten unverändert:

- E1 (ADR-0001 datiert die Packed-Array-Setter-Änderung auf 4.5+, die Referenz auf 4.7) ist nicht berichtigt; ohne Wirkung, weil 4.7.2 gepinnt ist.
- E2, E3 (Zahlenwerte der Geräte-IDs, Fokus-Signaturen in ADR-0007): weiter `unverified`.
- E4, E5 (Web-Verhalten von `Engine.max_fps`, `PackedByteArray`-Übergabe, Base64, `JSON.parse`): weiter „zu prüfen“ mit Rückfallregeln.
- E6 (COOP/COEP bei Godots PWA-Option): weiter für die spätere PWA-ADR.

Der Blick des Engine-Spezialisten findet in den neuen Teilen kein Anti-Muster: `kauf_vorpruefen` hängt als wirkungsfreie Abfrage an einer Lesesicht (kein Knoten, kein Signal), der Ereignisstrom bleibt ein gepacktes `PackedInt64Array`, das Antwortbudget misst vom Touch-Ereignis bis zum ersten Bild.

**GDD-Revisionsvermerke:** keine.

## Abdeckung von `architecture.md`

- Zahlen stimmen jetzt (227 + 14 = 241, 1 entfallen). Datenfluss 1 beschreibt den Leerlauf wie ADR-0003.
- Alle 20 MVP-Systeme stehen in Schichtenkarte und Module Ownership; keine verwaiste Architektur.
- Open Questions führen jetzt acht Fragen aus dem ersten Lauf mit Termin. Acht Teil-Lücken fehlen dort noch (siehe oben).

## Was vor Accepted noch fehlt

1. **ADR-0002:** Schnittstelle der eigenen Abschnitte (mit ADR-0005 offene Frage 1); Gründungsweg im `SpeicherPort` (TR-identitaet-007); Generation scheitert bei geöffneter Datenbank aus anderem Grund (`architecture.md`). Dazu weiter der WebKit-Rollback-Test.
2. **ADR-0006:** Steuerweg der Prognose aus der Oberfläche; Messen am Zwischenstand und Sichern des Hauptwerts im Nachholen (TR-nachweis-003, -004); dazu Prüfpunkt A.
3. **ADR-0007:** Belegung der 6 Werte und KI-Kommandos im Strom fest machen; erzwungenes Zeichnen für Schiffe AC-62.
4. **ADR-0004 / ADR-0005:** Lesewege `hausfarbe_hex` und Klasse-B-Werte zur Darstellung.

## Vor dem Gate-Check (Stand bei dieser Review)

| Punkt | Stand |
|---|---|
| `tests/unit/`, `tests/integration/` | ✅ eingecheckt |
| `.github/workflows/tests.yml` | ✅ eingecheckt |
| `design/accessibility-requirements.md` | ❌ fehlt |
| `design/ux/interaction-patterns.md` | ❌ fehlt (UX-Session arbeitet an `design/ux/`) |

`/gate-check pre-production` erst, wenn beide UX-Dateien da sind und die ADRs Accepted sind.

---

## Anhang: Rückverfolgungsmatrix (241 IDs)

Status: 🟡 gedeckt durch Proposed-ADR · 🟡 Vertrag = vom Modulvertrag/Datenformat aufgenommen · ⚠️ teilweise · ❌ geplant = spätere ADR vorgesehen. Anforderungstexte gekürzt; maßgeblich ist `tr-registry.yaml`.

| TR-ID (vorläufig) | System | Anforderung (gekürzt) | ADR | Status |
|---|---|---|---|---|
| TR-brennpunkte-001 | BM | Eine Maßnahme ist genau ein Spielerkommando `takt_setzen`, `schiffszahl_setzen` oder `grundsatz_setzen` mit ei… | ADR-0005 §4 (Z.120–122), §7 (Z.175) | 🟡 |
| TR-brennpunkte-002 | BM | Angeboten wird nur, was `kommando_pruefen` annimmt; der Aufruf ist wirkungsfrei. Bis zu 3 Brennpunkte × 3 Maßn… | ADR-0005 | 🟡 |
| TR-brennpunkte-003 | BM | Die Brennpunktliste ist eine ungespeicherte Lesesicht je Besitzer, berechnet aus Lesesichten von Engpass, Lini… | ADR-0005 §3 (Z.112), §7 (Z.193) | 🟡 |
| TR-brennpunkte-004 | BM | „Bearbeitet“ wird aus dem Log des laufenden Besuchs gelesen, nicht gespeichert; der Kern liefert die angenomme… | ADR-0005 | 🟡 |
| TR-brennpunkte-005 | BM | Hinweis „Ohne eigenen Nachweis“: Die Oberfläche braucht die Zahl der Maßnahmen im laufenden Fenster gegen `ein… | ADR-0005 §7 (Z.193, Log-Lesesicht); ADR-0001 E2 (Z.124) | 🟡 |
| TR-brennpunkte-006 | BM | Bestätigen nur im Kernzustand Live; in Nachholen, Pausiert und während des Zeitraffers gesperrt mit Grund „Net… | ADR-0005 §4 (Z.129); ADR-0007 §2, §7 (EingabeSperre) | 🟡 |
| TR-brennpunkte-007 | BM | Kandidaten für die Prognose sind fertige Kommandos mit absolutem Zielwert; beim Bestätigen prüft das besitzend… | ADR-0005 §7 (Z.175), §4 | 🟡 |
| TR-brennpunkte-008 | BM | Kein eigener Zustandsschlüssel, keine Zufallsziehung, keine Ereignisse → kein Spielstand-Abschnitt. | ADR-0005 §1 (Systemordnung), Risks Z.428, Neutral Z.419 | 🟡 |
| TR-brennpunkte-009 | BM | Die Oberfläche übernimmt eine neue Liste nur beim Öffnen, beim Schließen eines Sheets und nach jeder angenomme… | ADR-0007 §5 (Antwortbudget 100 ms), ADR-0008 §7 (Sonde) | 🟡 |
| TR-brennpunkte-010 | BM | Alle Stellschrauben sind Klasse B und stehen in der Klasse-B-Datei; eine Änderung erhöht die Regeldaten-Versio… | ADR-0004 | 🟡 |
| TR-einstieg-001 | EI L32, AC-1 L293 | Der Ladebildschirm steht bis zum Ladeergebnis von Spielstand: statisch, ohne Bewegung, ohne Bedienelement. Ein… | ADR-0002 Constraints L70; ADR-0005 L465 — Statischer Ladebildschirm ist UI; Ladezeit-Budget `project.yaml` nur genannt, auf keine Schicht verteilt, ungemessen. | ⚠️ |
| TR-einstieg-002 | EI L35–46, AC-2 L294 | Die Verteilung auf genau einen Bildschirm folgt dem Ladeergebnis L1 bis L10 und dem Kontext Tab oder App. | ADR-0002 Key Interfaces (`geladen`, L1 bis L10) | 🟡 |
| TR-einstieg-003 | EI L39, L50, AC-3 L295, OQ-1 L339 | Der Host erkennt Tab gegenüber Home-Screen-App und iOS gegenüber anderen Systemen für den Text der Anleitung. … | Web-Plattform-Bündel (architecture.md L210; ADR-0007 §8 L140) — iOS-Erkennung ausdrücklich dorthin verschoben; `display-mode` nur im Spielstand-Adapter (ADR-0002 §1, TR-spielstand-014). | ❌ geplant |
| TR-einstieg-004 | EI L50; Spike 3 L72–75 | Installation: Die Anleitung hat keinen Install-Knopf, weil iOS keine Aufforderung bietet. Ein Web-Manifest mit… | ADR-0003 (benannt, entschieden in späterer ADR) | ❌ geplant |
| TR-einstieg-005 | EI L46, L138 | Fehlt IndexedDB (privates Fenster): Dialog, danach Gründungsblatt; die Welt lebt nur im Arbeitsspeicher, der K… | ADR-0002 §9 Schritt 2, Key Interfaces (`nicht_verfuegbar`), §14 (Fake) | 🟡 |
| TR-einstieg-006 | EI L95, AC-12 L313 | Der Abschnitt `einstieg` liegt außerhalb der Prüfsumme des Simulationszustands und in der Datenprüfsumme. Er r… | ADR-0005 §7 (Schreibweg) — Schnittstelle zum Spielstand offen (ADR-0005 offene Frage 1) | ⚠️ |
| TR-einstieg-007 | EI L58, AC-11 L309, AC-22 L329 | Einstieg sendet keine Kommandos und liest nur Lesesichten. Ein Lauf mit Einstieg und einer ohne ergeben diesel… | ADR-0007 §2 L89; ADR-0005 §7 L181/L197; ADR-0008 §4 Scans | 🟡 |
| TR-einstieg-008 | EI L58, AC-5 L300; EO L129–131 | Solange ein Schritt steht, wirken nur die Knöpfe der Textkarte. Karte, Leiste und Sheets nehmen nichts an, der… | ADR-0007 | 🟡 |
| TR-einstieg-009 | EI L80–82, AC-9 L307 | Teil 2 startet nach einer Bedingung über 17, 16, Nachweis, Kern Live und Brennpunkte, geprüft zu vier Ereignis… | ADR-0005 §7 — Leseweg der Klasse-B-Werte des Nachweises offen (ADR-0005 offene Frage 2) | ⚠️ |
| TR-einstieg-010 | EI L260 | Der Text skaliert mit der Systemschrift bis 200 %. Die Textkarte wächst nach oben, die Knöpfe bleiben unter `d… | geplant: Web-Plattform-Bündel (`architecture.md`, Später) | ❌ geplant |
| TR-engpass-001 | engpass | Kaikapazität je ohne eigene `quelle`; Kern Regel 16 nennt diese Ausnahme inzwischen selbst. Zustand hält `kais… | ADR-0005 §6 (Z.164), §2; Folge-Tabelle Z.509 | 🟡 |
| TR-engpass-002 | engpass | Synchrone API: `kai_anfragen`, `kai_freigeben`, `kai_verlassen`; Rückruf `kai_zugewiesen` an Schiffe im selben… | ADR-0005 | 🟡 |
| TR-engpass-003 | engpass | Warteschlange speichert keine Reihenfolge; Ordnung wird bei jeder Zuweisung aus Grundsatz + Alterssicherung + … | ADR-0005 §2; ADR-0001 Constraints Z.82 | 🟡 Vertrag |
| TR-engpass-004 | engpass | `lade_regeln` liefert Wahl Beim Laden, Höchstmenge, `umstieg_grenze_teu`; Bremse prüft bei jedem Aufruf die ak… | ADR-0005 §8, Matrix Z.216 | 🟡 |
| TR-engpass-005 | engpass | Keine Ereignisse, keine Zufallsziehungen, `rund_div`, kein Fließkomma; einzige `ab_div`-Ausnahme `kais_noetig`… | ADR-0005 | 🟡 |
| TR-engpass-006 | engpass | Zustandsschlüssel `engpass` Version 1: abweichende `kais`, `belegt`, Warteschlangen mit `anfrage_t`, `stau_sei… | ADR-0005, ADR-0002 | 🟡 |
| TR-engpass-007 | engpass | Kommandos `grundsatz_setzen` und `kais_setzen`, Ablehnungsgründe in Reihenfolge. | ADR-0005 §4, Z.122 und Z.127 | 🟡 |
| TR-engpass-008 | engpass | Engpass ist gelesen, nicht gespeichert; Lesesicht je und je Besitzer höchstens `engpass_max` 3 nach Schwere pl… | ADR-0005 §3 (Z.112), §7 Lesewege; ADR-0007 §1 | 🟡 |
| TR-engpass-009 | engpass | Steigt `start_kais` durch neue Regeldaten, weist Engpass beim Laden nach Regel 4 zu: nach der Übernahme des Sp… | ADR-0004, ADR-0002, ADR-0005 | 🟡 |
| TR-engpass-010 | engpass | Tippantwort ≤ 100 ms, Wahl ändert nur Anzeige. | ADR-0007 §5 (Antwortbudget 100 ms), ADR-0008 §7 (Sonde) | 🟡 |
| TR-ereignisse-001 | EV | Ein Stammobjekt „Weltplan“ nach den Häfen; seine `quelle` ist Quelle aller Ereignisse und Ziehungen des System… | ADR-0005 | 🟡 |
| TR-ereignisse-002 | EV | Drei Ereignisarten `ereignis_planen`, `ereignis_beginn`, `ereignis_ende`, Phasen aus der Regeldatei; Ereigniss… | ADR-0005 | 🟡 |
| TR-ereignisse-003 | EV | Fünf Ziehungen je Planung über `zufall_wert`/`zufall_bereich` mit Index `8·k + i`, streng steigend je Quelle u… | ADR-0005 | 🟡 |
| TR-ereignisse-004 | EV | Unabhängig von Spieler- und KI-Kommandos: Kontrollverläufe sehen dieselben Ereignisse; einzige Ausnahme ist ei… | ADR-0001 Entscheidung 1 (Überlauf nach t + 1); ADR-0006 Guidelines | 🟡 |
| TR-ereignisse-005 | EV | `vorlauf_s` > `horizont_s` als Querprüfung von Klasse A gegen Klasse B: Verletzt `vorlauf_s` sie schon gegen d… | ADR-0004 | 🟡 |
| TR-ereignisse-006 | EV | Beginn ruft `nachfrage_faktor` bei Fracht und Nachfrage; Ablehnung → sofort Beendet, eigener Fehlerzähler +1. | ADR-0005 | 🟡 |
| TR-ereignisse-007 | EV | Zustand `ereignisse` v1, in der Prüfsumme; Aufräumen nur in `ereignis_planen`. | ADR-0005 §2, §13 (Z.269) | 🟡 |
| TR-ereignisse-008 | EV | Lesesicht auch im Fork; die KI liest sie nicht. | ADR-0005 §7 (Z.192); ADR-0001 E4 | 🟡 |
| TR-ereignisse-009 | EV | Alle drei Ereignisarten im Ereignisstrom für Zeitraffer und Logbuch. | ADR-0007 §3 (Inhalt des Ereignisstroms: `ereignis_*`) | 🟡 |
| TR-ereignisse-010 | EV | Kosten etwa 3 Kern-Ereignisse und 15 Ziehungen je Spieltag, vernachlässigbar gegen 26 000 Ereignisse je Tag. | ADR-0005 §12 — Kosten plausibel klein, aber Ereignisbudget je System bewusst ungemessen und unverteilt. | ⚠️ |
| TR-ereignisse-011 | EV | Test-Seams im Kern: `ereignisse_setzen`, Lesezugriff auf k, F und den Terminkalender, Schalter „`ereignis_plan… | ADR-0008, ADR-0005 | 🟡 |
| TR-ereignisse-012 | EV | Nachholen in einem Aufruf ergibt dieselbe P, denselben Abschnitt und denselben Ereignisstrom wie Sekunde-für-S… | ADR-0008 | 🟡 |
| TR-fracht-001 | fracht | Ladung ist Bewegungsobjekt; Häfen sind Stammobjekte der Welt. Beim Teilen bekommt der fahrende Teil nur eine n… | ADR-0005 §2 (Zustandsabschnitt), ADR-0001 Entscheidung 5 (keine Tags); nur in ADR-0005 §10 als „überholt“ genannt | 🟡 Vertrag |
| TR-fracht-002 | fracht | Ereignisse `fracht_entsteht` und `nachfrage_wandel`. | ADR-0005 | 🟡 |
| TR-fracht-003 | fracht | Zufall nur über `zufall_wert` mit Index 3n/3n+1/3n+2; Index steigt auch ohne Ladung; Start über Art `fracht_st… | ADR-0005 | 🟡 |
| TR-fracht-004 | fracht | Ganzzahl-Determinismus: `rund_div` überall, `ab_div` nur an drei benannten Stellen, `zufall_bereich = >> 32`, … | ADR-0001 Constraints Z.82; ADR-0008 §4 (Z.128, Z.130); ADR-0005 §2 | 🟡 |
| TR-fracht-005 | fracht | Zustand `fracht` Version 1: Gewichte, Faktoren, wartende und fahrende Ladungen, Zähler und Index je Hafen, Men… | ADR-0005 §2 | 🟡 Vertrag |
| TR-fracht-006 | fracht | Wegplan je Besitzer ist abgeleiteter Cache außerhalb des Zustands; wird nach Laden vor dem ersten Ereignis neu… | ADR-0008, ADR-0005, ADR-0002 | 🟡 |
| TR-fracht-007 | fracht | Synchrone API für Schiffe: `ladung_holen`, `ladung_abgeben`, `ladung_zurueck`, `linie_bedient`; Posten = Kennu… | ADR-0005 | 🟡 |
| TR-fracht-008 | fracht | Meldet `fracht_abgeliefert` ohne Tags synchron an Wirtschaft. Nimmt `nachfrage_faktor` von Ereignisse an; Ende… | ADR-0005 | 🟡 |
| TR-fracht-009 | fracht | Lesesicht Regel 14: wartende TEU je Hafen, erste Linie des Wegplans je, wartende TEU je Linie/Richtung, Weg ja… | ADR-0005 §3, §2 (Wegplan abgeleitet) | 🟡 Vertrag |
| TR-fracht-010 | fracht | Ereignisbudget: `fracht_ereignisse_tag` ≤ 12·86400/`T_min_s`+1; Anteil am gemeinsamen Budget 7800/Tag. Messung… | ADR-0005 §12 (Z.265); ADR-0008 §7 — Ereignisbudget je System bewusst offen, nur Messwerkzeug festgelegt; 7 800/Tag nicht aufgeteilt. | ⚠️ |
| TR-fracht-011 | fracht | Tipp auf Hafen/Linie → Panel ≤ 100 ms bis zum ersten Frame, gemessen auf dem iPhone 18 Pro. | ADR-0007 §5 (Antwortbudget 100 ms), ADR-0008 §7 (Sonde) | 🟡 |
| TR-fracht-012 | fracht | Fork der Prognose/Nachweis muss `fracht` vollständig mitführen; Speichern/Laden in frischer Instanz liefert id… | ADR-0002, ADR-0008 | 🟡 |
| TR-identitaet-001 | RI L49–50; SK Regel 26 L83 | Bei der Anlage einer Welt entsteht als Erstes der Abschnitt `identitaet`, noch vor dem Startzustand von Invest… | ADR-0005 §1 L92 (Systemordnung `identitaet` zuerst), §2 | 🟡 |
| TR-identitaet-002 | RI L51, AC-9 L242 | Die Lesesicht `identitaet_lesen` liefert `name`, `hausfarbe_schluessel`, `hausfarbe_hex`, `heimathafen`, `heim… | ADR-0005 §3; §7 L192 | 🟡 |
| TR-identitaet-003 | RI L39, L151, AC-10 L243 | Die Hausfarbe wird als Schlüssel gespeichert. Den Hex-Wert liefern die Darstellungsdaten. Ist der Schlüssel un… | ADR-0004 §4 — Quelle von `hausfarbe_hex` offen (ADR-0005 offene Frage 3) | ⚠️ |
| TR-identitaet-004 | RI L50, AC-7 L250 | Abschnitt und Lesesicht laufen headless und deterministisch. Zwischenstand, Prognose-Fork und Kontrollverlauf … | ADR-0001 Entscheidung 4; ADR-0005 §1/§2 (`kopieren`); ADR-0006 §3 | 🟡 |
| TR-identitaet-005 | RI L78, AC-17 L258, OQ-1 L268 | Texteingabe im Godot-Web-Build auf iPhone und Android: Tastatur, Umlaute und das automatische `’` von iOS. Das… | ADR-0007 (benannt, entschieden in späterer ADR) | ❌ geplant |
| TR-identitaet-006 | RI L90–98, L108, L122 | Die Namensformeln brauchen Unicode-Kategorien, NFC-Normalisierung und Casefolding. Ob GDScript oder die Engine… | „Text und Lokalisierung“ (architecture.md L212) — NFC und Casefolding ausdrücklich dort vorgesehen, in GDScript ungeprüft. | ❌ geplant |
| TR-identitaet-007 | RI L41–45, L140–141, AC-13 L251 | Gründung: Erst die Bestätigung beansprucht eine neue Generation und schreibt den Startzustand in beide Plätze.… | ADR-0002 §6, §9 Schritt 2, Key Interfaces; ADR-0007 §7 `EingabeSperre` — Generation und zwei Plätze gedeckt; Gründungsweg (Startzustand schreiben ohne Laden) fehlt im `SpeicherPort`, ebenso Fehlerzustand. | ⚠️ |
| TR-identitaet-008 | RI L149–150, AC-11 L244 | Ladeprüfung: Fehlt `identitaet`, ist der Name leer oder länger als 32 Codepunkte, scheitert das Laden. Für `id… | ADR-0005 §2 (`abschnitt_lesen` → false); ADR-0002 §9 Schritt 5 | 🟡 |
| TR-identitaet-009 | RI L144, L205 | Bei offener Bildschirmtastatur rückt das Blatt darüber, und „Reederei gründen“ bleibt sichtbar. Dafür braucht … | ADR-0007 (benannt, entschieden in späterer ADR) | ❌ geplant |
| TR-investitionen-001 | IN | Vier Kaufkommandos über die gemeinsame Kommandoschnittstelle, gleich für Spieler und KI. | ADR-0005 §4 (Z.124–125) | 🟡 |
| TR-investitionen-002 | IN | Prüfreihenfolge Nutzdaten → Zielsystem → `kauf_pruefen`, erster Grund gilt; Ausnahme `kai_kaufen`; bei `linie_… | ADR-0005 | 🟡 |
| TR-investitionen-003 | IN | Wirkung wiederholt die ganze Prüfung; Buchung und Teilwirkung des Zielsystems atomar im selben Schritt; Scheit… | ADR-0005 | 🟡 |
| TR-investitionen-004 | IN | KI-Kommandos sind direkt nach der Prüfung angenommen, wirken aber erst am Ende der Sekunde; höchstens ein Kauf… | ADR-0005 | 🟡 |
| TR-investitionen-005 | IN | Die Prüfung merkt die `quelle` neuer Stammobjekte vor und schreibt sie in die Nutzdaten. | ADR-0005 | 🟡 |
| TR-investitionen-006 | IN | Eingriffs-IDs: `linie_kaufen`, `kai_kaufen`, `linie_aufloesen` ja, `schiff_kaufen`, `region_erschliessen` ID 0… | ADR-0005 §4 (Z.120, Z.124–125); ADR-0001 E5 | 🟡 |
| TR-investitionen-007 | IN | Entfallen: Tag-Listen, `tags_je_objekt_max`, `tags_gekappt` und `eingriff_anlegen` gibt es im MVP nicht mehr; … | — (entfallen seit dff2672) | entfallen |
| TR-investitionen-008 | IN | `kauf_vorpruefen` als eigene Vorprüfung außerhalb der Kommandoprüfung, damit geloggte Käufe im Kontrollverlauf… | ADR-0005 §7 (`kauf_vorpruefen` als Abfrage der Investitionen-Lesesicht) | 🟡 |
| TR-investitionen-009 | IN | Zustand `investitionen` v1, in der Prüfsumme. | ADR-0005 §2 | 🟡 Vertrag |
| TR-investitionen-010 | IN | Startzustand je Besitzer ohne Kommando-Log in Bereich 1 und in fester Reihenfolge, nach `identitaet`. | ADR-0005 | 🟡 |
| TR-investitionen-011 | IN | Lesesicht je Besitzer: Regionen, `erschlossen`, Preise, Deckung durch die Kasse, Stilmaß. | ADR-0005 §3 | 🟡 Vertrag |
| TR-investitionen-012 | IN | Determinismus: 0 Zufall, 0 Ereignisse; live, in einem Stück nachgeholt und nach Speichern/Laden bitgleiche P, … | ADR-0005 §4, §7 (Z.174, Z.183); ADR-0008 §4 | 🟡 |
| TR-investitionen-013 | IN | Preise und Grenzen in Regeldaten Klasse A, `kaufpreis` aus den Weltdaten; Ladeprüfung inkl. Kreuzprüfungen, Sm… | ADR-0004 | 🟡 |
| TR-investitionen-014 | IN | `linie_kaufen` und `kai_kaufen` tragen den Kaufpreis in den Nutzdaten. Prüfung und wiederholte Prüfung in der … | ADR-0005 §4 (Z.133); ADR-0002 §9 Schritt 11 | 🟡 Vertrag |
| TR-karte-001 | KN L30, AC-12 L540 | Die Karte liest nur Lesesichten von Weltdaten, Liniennetz, Schiffe, Engpass, Fracht, Brennpunkte, Prognose, Na… | ADR-0007, ADR-0008 | 🟡 |
| TR-karte-002 | KN L31, AC-13 L541 | Ein Bild, ein Snapshot: Alle Ebenen eines Bildes tragen dieselbe Snapshot-Kennung. Nur fahrende Rümpfe werden … | ADR-0007 | 🟡 |
| TR-karte-003 | KN L80, `bildrate` L264–278, AC-8 L536, AC-33 L573 | Render-on-Demand: Neu gezeichnet wird nur bei neuem Snapshot, Übergang oder Ziehen. Im Leerlauf gilt `welle_fp… | ADR-0003, ADR-0007 | 🟡 |
| TR-karte-004 | KN L75, L340, AC-11 L539 | Touch: Nur der erste Finger zählt. Seine Touch-ID wird beim Aufsetzen gemerkt, denn iOS liefert IDs ≠ 0. Ein T… | ADR-0007 | 🟡 |
| TR-karte-005 | KN L340, L494, AC-35 L575, OQ-4 L595 | Im Web-Export sind Browser-Zoom, Doppeltipp-Zoom, Pull-to-Refresh und Zurück-Wischen technisch gesperrt. Die S… | ADR-0007 (benannt, entschieden in späterer ADR) | ❌ geplant |
| TR-karte-006 | KN L66, L396, L414, AC-14 L542, AC-34 L574, AC-44 L584, OQ-1 L592 | Die Platzwahl läuft nur bei geänderter Geometrie, nie je Bild und nie beim Ziehen. Ein Lauf darf über mehrere … | ADR-0007 | 🟡 |
| TR-karte-007 | KN AC-33 L573, AC-34 L574, AC-39 L579 | Bildrate: Beim Ziehen in der Nahsicht ≥ 55 FPS, höchstens ein Bild Versatz zum Finger. Die Treffer-Meldung an … | ADR-0007 | 🟡 |
| TR-karte-008 | KN L125–127, L487–489 | Schnittstellen: Ruf-Eingänge Nah, Welt, Fokus, Linienfilter, Hafenauswahl, Hafenwahl und Sheet-Oberkante, Lauf… | ADR-0007 §1, §5, §7 | 🟡 Vertrag |
| TR-karte-009 | KN L333, AC-21 L552, L140 | Ändern sich Bildmaß, Drehung, Browserleiste oder Safe Area, werden `massstab_ue` und Platzwahl ohne Übergang n… | ADR-0007 (benannt, entschieden in späterer ADR) | ❌ geplant |
| TR-karte-010 | KN L320, L350 | Im versteckten Tab zeichnet die Karte nichts. Bei der Rückkehr und bei einem Snapshot, der in der Zeit zurücks… | ADR-0003, ADR-0007 | 🟡 |
| TR-karte-011 | KN L80, L351, AC-24 L558 | Reduzierte Bewegung schaltet die Heckwelle und alle Übergänge ab; es erscheint nur das Schlussbild. Ein Umscha… | Web-Plattform-Bündel (`prefers-reduced-motion`, L210); ADR-0007 §5 — Verhalten ist UI, aber Quelle und Live-Umschaltung der Einstellung sind dorthin verschoben. | ❌ geplant |
| TR-karte-012 | KN L43–62, AC-15 L543 | Feste Ebenenfolge 1 bis 14. Innerhalb einer Ebene ist nach `quelle` sortiert, damit nichts flackert. Die Zeich… | ADR-0007 §5; ADR-0005 §6 (`quelle`); ADR-0008 §6 — Stabile Zeichenordnung nicht festgelegt; Test-Seam „Zeichenliste“ fehlt in der Seam-Tabelle ADR-0008 §6. | ⚠️ |
| TR-kern-001 | simulationskern | headless, ganzzahlig, deterministisch | ADR-0001 Entscheidung 1 | 🟡 |
| TR-kern-002 | simulationskern | Ereigniswarteschlange (Zeit, Phase, Quelle, Nummer), PRNG je Ziehung | ADR-0001 Entscheidung 1; ADR-0005 §5 | 🟡 |
| TR-kern-003 | simulationskern | Kommando-Log, Journal, `kommando_pruefen` | ADR-0001 Entscheidung 2; ADR-0002 | 🟡 |
| TR-kern-004 | simulationskern | Eingriffs-IDs | ADR-0001 Entscheidung 5 | 🟡 |
| TR-kern-005 | simulationskern | Besitzer und `quelle` | ADR-0001 Entscheidung 1; ADR-0005 §6 | 🟡 |
| TR-kern-006 | simulationskern | Ergebnis je Eingriff aus Kontrollverlauf | ADR-0001 Entscheidung 3; ADR-0006 | 🟡 |
| TR-kern-007 | simulationskern | Kontingente ≤ 5 | ADR-0001 Entscheidung 6; ADR-0004 §6 | 🟡 |
| TR-kern-008 | simulationskern | Nachholen in Zeitscheiben | ADR-0001 Entscheidung 3 | 🟡 |
| TR-kern-009 | simulationskern | Snapshot, Ereignisstrom mit `t_lauf` | ADR-0001 Entscheidungen 1, 2; ADR-0007 | 🟡 |
| TR-kern-010 | simulationskern | Fork mit Ersatz-Seed, Rangfolge | ADR-0001 Entscheidungen 3, 4 | 🟡 |
| TR-kern-011 | simulationskern | Speichern über eigene IndexedDB | ADR-0001 Entscheidung 1; ADR-0002 | 🟡 |
| TR-kern-012 | simulationskern | Zustände Laden, Nachholen, Live, Pausiert | ADR-0001 Entscheidung 3 | 🟡 |
| TR-kern-013 | simulationskern | kein Bild über Budget + `c_max_us` | ADR-0001 Entscheidung 3; ADR-0005 §11 | 🟡 |
| TR-kern-014 | simulationskern | Versuche nach Abbruch | ADR-0001 Entscheidung 3 | 🟡 |
| TR-ki-001 | KI | Besitzer 2 im MVP, Besitzer 2–4 in Stufe 1; Konto und Startzustand bei der Weltanlage. | ADR-0005 §6 (Z.164, Z.166) | 🟡 |
| TR-ki-002 | KI | Eigenes Ereignis `ki_zug` mit Ereignisart-ID 30 und Phase 60, Quelle = `quelle` des KI-Kontos, Takt `ki_takt_s… | ADR-0005 | 🟡 |
| TR-ki-003 | KI | Der Zug läuft in Nachholen, Live, jedem Fork und jedem Kontrollverlauf; in Forks und Kontrollverläufen werden … | ADR-0005 | 🟡 |
| TR-ki-004 | KI | Höchstens ein Kommando je Zug mit Eingriffs-ID 0, ohne Tag-Liste; je Zug ≤ 8 `kommando_pruefen` und ≤ 4 `kauf_… | ADR-0005 | 🟡 |
| TR-ki-005 | KI | Kein Zufall, nur Ganzzahl; gleicher Zustand → gleiches Kommando, auch im Prognose-Fork. | ADR-0005 §7 (Z.176); ADR-0001 Constraints Z.82 | 🟡 |
| TR-ki-006 | KI | KI-Kommandos werden ohne Journal direkt nach der Prüfung angenommen, stehen im Log vor Spielerkommandos dersel… | ADR-0005 | 🟡 |
| TR-ki-007 | KI | Zustand `ki` v1 nur `grundsatz_seit` je Besitzer, in der Prüfsumme; fehlender Schlüssel → Migration auf Startz… | ADR-0002 §8 (fehlender Abschnitt mit vorgesehener Migration) | 🟡 |
| TR-ki-008 | KI | Pro Zug Lesezugriff auf Lesesichten von Liniennetz, Schiffe, Fracht, Engpass, Wirtschaft, Investitionen und `i… | ADR-0008, ADR-0005 | 🟡 |
| TR-ki-009 | KI | Budget `ki_zug_us`: Planwert ≤ 380 µs auf dem Referenzgerät, Summe 72 960 µs für 8 Tage Nachholen; ein p99 zwi… | ADR-0008, ADR-0005 | 🟡 |
| TR-ki-010 | KI | Regeldaten Klasse A, nur `ki_zug_us` und `ki_name` Klasse B; Ladeprüfung Heimathafen/Ersatzhafen. Eigener Absc… | ADR-0004 | 🟡 |
| TR-ki-011 | KI | `linie_kaufen` und `region_erschliessen` der KI erscheinen im Ereignisstrom für das Logbuch. | ADR-0007 §3 — KI-Kommandos im Strom und ihr Zweck offen (ADR-0007 §3, offene Fragen 2 und 3) | ⚠️ |
| TR-liniennetz-001 | liniennetz | Linie ist Stammobjekt mit fester Feldliste. Die Linie speichert keine Eingriffs-ID und keine Tag-Liste; die ID… | ADR-0001 Entscheidung 5, ADR-0005 §2; in ADR-0005 §10 als „überholt“ genannt | 🟡 Vertrag |
| TR-liniennetz-002 | liniennetz | Zustandsschlüssel `liniennetz` Version 1, Linien aufsteigend nach `quelle`, Felder in Reihenfolge von Regel 1;… | ADR-0002 | 🟡 |
| TR-liniennetz-003 | liniennetz | Synchrone Aufruf-API für Schiffe und Reisen: `abfahrt_reservieren`, `abfahrt_erfolgt`, `abfahrten_neu`, `abfah… | ADR-0005 | 🟡 |
| TR-liniennetz-004 | liniennetz | Kommandos `takt_setzen`, `linie_aufloesen`, `linie_anlegen` nur als Teilprüfung/-wirkung von `linie_kaufen`; f… | ADR-0005 | 🟡 |
| TR-liniennetz-005 | liniennetz | KI-Kommandos werden nach Prüfung angenommen, wirken am Ende der Sekunde; KI gibt höchstens ein Kaufkommando je… | ADR-0005 | 🟡 |
| TR-liniennetz-006 | liniennetz | Keine eigenen Ereignisarten, keine Zufallsziehungen, alle Zeiten Sekunden `skala` 1, `KEINE` = −1. Meldungen `… | ADR-0005 | 🟡 |
| TR-liniennetz-007 | liniennetz | Abfahrt ist Bewegungsobjekt mit Kennung aus `quelle` der Linie + Zähler `abfahrt`; keine Liste offener Abfahrt… | ADR-0001 E1 (Z.112); ADR-0005 §2, §6 | 🟡 Vertrag |
| TR-liniennetz-008 | liniennetz | Lesesicht je Linie und `bedarf_vorschau` ohne Zustandsänderung; `lage` wird gelesen, nicht gespeichert; Eingab… | ADR-0005 | 🟡 |
| TR-liniennetz-009 | liniennetz | 64-Bit-Ganzzahlarithmetik ohne Division in `lage`. | ADR-0001 Constraints Z.82; ADR-0005 §3 (`lage`) | 🟡 Vertrag |
| TR-liniennetz-010 | liniennetz | Regeldaten Klasse A: `takt_stufen_s`, `haefen_je_linie_max` 4, `linien_max` 12, `abstaende_fenster`, `lage_sch… | ADR-0004 | 🟡 |
| TR-liniennetz-011 | liniennetz | Nachhol-Budget: 48 h Nachholen mit `SZ`-Dichte und echten Systemen unter `nachhol_budget_us` 2 000 000 auf iPh… | ADR-0008 | 🟡 |
| TR-liniennetz-012 | liniennetz | Tippantwort ≤ 100 ms vom Bedienelement, ohne auf den Kern zu warten. | ADR-0007 §5 (Antwortbudget 100 ms), ADR-0008 §7 (Sonde) | 🟡 |
| TR-messung-001 | TM L28, AC-1 L343, AC-2 L344 | Die Messung läuft nur auf der Host-Seite. Sie schreibt nie in Simulationszustand, Log oder Journal und vergibt… | ADR-0005, ADR-0008, ADR-0007 | 🟡 |
| TR-messung-002 | TM L28, L242–244, AC-22 L371 | Host-Eingänge: Wanduhr UTC, Zeitzonen-Offset und Build-Kennung. Der Kern sieht keine Wanduhr. | ADR-0003 | 🟡 |
| TR-messung-003 | TM L33–47, AC-4 L346, AC-26 L373, AC-27 L375 | Ein Besuchssatz entsteht bei einem von drei Auslösern. Er wird vor dem Sicherungspunkt am Ende des Nachholens … | ADR-0005 §7 (Schreibweg, Zeitpunkt) — Schnittstelle offen | ⚠️ |
| TR-messung-004 | TM L65, `messung_groesse` L160–175, AC-9 L351, AC-13 L355 | Der Abschnitt `messung` hat höchstens 14 072 B binär. Er liegt außerhalb der Prüfsumme des Simulationszustands… | ADR-0005 §7 (Schreibweg) — Schnittstelle und Obergrenze offen | ⚠️ |
| TR-messung-005 | TM L29 | Die Schalter sind Klasse-B-Daten außerhalb der Regeldaten-Version. Ein Umschalten ändert weder Version noch Zw… | ADR-0004 §1 L86–87 | 🟡 |
| TR-messung-006 | TM L52–61, L89–93 | Lesezugriffe: die Nachweis-Lesesicht bei Bereit, die Prognose-Ablage, Investitionen und Käufe nach `t_i` für S… | ADR-0007 | 🟡 |
| TR-messung-007 | TM L72, L181–195, L304–318, AC-24 L380 | „Messung teilen“ erzeugt kompaktes JSON `LWME` v1, mit „Als Text kopieren“ und „Datei teilen“. Große Ganzzahle… | ADR-0002 §13 (`download_buffer` aus Tipp); ADR-0004 §2 — Datei-Download-Muster vorhanden; Zwischenablage, Teilen-API und int64-sichere `LWME`-Kodierung nicht entschieden. | ⚠️ |
| TR-messung-008 | TM AC-25 L384 | Budget auf dem Referenzgerät: Teilen ≤ 100 ms, Übernahme eines Fensters mit 3 Eingriffen ≤ 1 ms. | ADR-0008 §7/§8 (Sonden, Messung in der Story) — Messwerkzeug vorhanden; Budget 100 ms/1 ms in keiner ADR, Teilen im Hauptthread ohne Scheibenplanung. | ⚠️ |
| TR-messung-009 | TM L66, OQ-7 L399 | Der Export-Build muss eine Versionskennung setzen, die das Spiel zur Laufzeit lesen kann. | ADR-0003 L273 → ADR-0008 L138 — Build-Kennung als Host-Eingang benannt; wie der Export sie setzt, regelt keine ADR, „Build und Auslieferung“ nennt sie nicht. | ⚠️ |
| TR-messung-010 | TM L71, AC-23 L379 | Das Spiel zeigt aus der Messung nichts an: keinen Tageszähler, keine Quote, kein Prozent, keine Serie. Ein Sch… | ADR-0007 §4; ADR-0008 §4 Scans | 🟡 Vertrag |
| TR-messung-011 | TM L210 | Versionierung: Ist die Version von `messung` höher als die des Builds, heißt es „Bitte aktualisieren“. Ist sie… | ADR-0002 §8 (zu neue Abschnittsversion) | 🟡 |
| TR-nachweis-001 | NW | Bei Annahme jedes Spielerkommandos mit ID ≠ 0 entsteht ein Eintrag; KI-Kommandos und ID 0 nie. Den gezahlten B… | ADR-0005 | 🟡 |
| TR-nachweis-002 | NW | Je Fenster ein Kontrollverlauf je Eingriff in zwei getrennten Kontingenten, Plätze in Log-Reihenfolge, plus ab… | ADR-0006 §3 Auftrag (Z.106–109); ADR-0001 E6 | 🟡 |
| TR-nachweis-003 | NW | Fünf Messwerte je Verlauf am Zwischenstand `t_z` und am Fensterende `t_ende` sekundengenau lesbar, nur Besitze… | ADR-0005 §7 (Z.195); ADR-0006 §3, Diagramm Z.150 — Lesewege da; Messung am Zwischenstand `t_z` und Halt auf Sekundengrenze im Kontrollrechner nicht geregelt. | ⚠️ |
| TR-nachweis-004 | NW | Der Hauptwert wird am Fensterende gesichert, auch mitten im Nachholen; ein zweites Öffnen ändert ihn nicht. | ADR-0001 E3 (Z.142); ADR-0006 §3 Fälligkeit — Zielzeit-Festlegung geregelt; Sichern des Hauptwerts mitten im Nachholen (Haken im Hauptverlauf) fehlt. | ⚠️ |
| TR-nachweis-005 | NW | Die Ergebnisse eines Fensters werden atomar sichtbar, erst wenn alle Verläufe fertig oder endgültig „nicht erm… | ADR-0006 §3 Reihenfolge (Z.120) | 🟡 |
| TR-nachweis-006 | NW | Zustandsautomat je Eintrag Offen → Wartet → Wird gerechnet → Bereit → Gesehen → Im Logbuch → Verworfen; „Wird … | ADR-0006 §3 Auftrag (Status gespeichert), Unterbrechungen | 🟡 |
| TR-nachweis-007 | NW | Kontrollverläufe rechnen nacheinander, nie parallel, das älteste Fenster zuerst. Fällige Aufträge rechnen im N… | ADR-0003 | 🟡 |
| TR-nachweis-008 | NW | Nach Tab-Schließen startet ein Verlauf neu ab seinem Zwischenstand, höchstens `kontroll_versuche_max` Mal, dan… | ADR-0006 §3 (Z.115, Z.126); ADR-0001 E3 (Z.167) | 🟡 |
| TR-nachweis-009 | NW | „Nicht ermittelt“ mit genau fünf Gründen; nie geschätzt. | ADR-0006 §3, Guidelines Z.160 | 🟡 |
| TR-nachweis-010 | NW | Persistenz der Einträge in `verwaltung`, außerhalb der Prüfsumme; `nachweis_fenster_max` 21 Fenster, ≤ 1 536 B… | ADR-0006 Guidelines Z.157; ADR-0005 Z.419; ADR-0002 §7 | 🟡 |
| TR-nachweis-011 | NW | Determinismus: nur Ganzzahl, 0 Fließkomma-Typen und -Literale im Quelltext; Schwellen beim Fertigstellen festg… | ADR-0008 | 🟡 |
| TR-nachweis-012 | NW | Lesesicht für Karte, Rückkehr-Ansicht, Logbuch und Test-Messung: Fenster nach Beginn, Einträge in Log-Reihenfo… | ADR-0005 §7 (Z.190–191); ADR-0006 Diagramm Z.151 | 🟡 |
| TR-nachweis-013 | NW | Rendering-Budget der Schließ-Folge: Halten 400 ms, Versatz 150 ms je Bahn, ab Schritt 2 ≤ 1 000 ms bzw. ≤ 1 60… | ADR-0007 §5 (Tween, Render-on-Demand) | 🟡 Vertrag |
| TR-nachweis-014 | NW | Nachweis-Stellschrauben stehen in einer Klasse-B-Datei außerhalb der Regeldaten-Version; eine Änderung verwirf… | ADR-0004 §1 (Z.92), Validation Z.373 | 🟡 |
| TR-nachweis-015 | NW | Beim Fertigstellen liest der Nachweis die Prognose-Ablage der Eingriffs-ID und rechnet `sp` neu aus `delta` un… | ADR-0005 §7 (Leseweg Prognose-Ablage); ADR-0006 §2 | 🟡 |
| TR-nachweis-016 | NW | Verdrängung: Es gibt höchstens `zwischenstand_max` Zwischenstände. Legt ein Eingriff einen dritten an, verdrän… | ADR-0006 §3 Verdrängung (Z.122); ADR-0001 E3 (Z.157–161) | 🟡 |
| TR-nachweis-017 | NW | Der Kern bietet die Lesesicht `verdraengt_bei_naechstem_eingriff` mit dem betroffenen Fenster; die Entscheidun… | ADR-0001 E3 (Z.161); ADR-0006 §3 (Z.122) | 🟡 |
| TR-oberflaeche-001 | EO L19, L145, L353; SK L464 | 17 liest keinen Kernzustand direkt, nur Lesesichten über `LesesichtPort`, dazu den Kern-Status mit Zustand und… | ADR-0005, ADR-0007 | 🟡 |
| TR-oberflaeche-002 | EO L75, AC-14 L536 | Jedes Maßnahmen-Feld wird beim Öffnen und bei jedem neuen Snapshot mit `KommandoPort.kommando_pruefen` geprüft… | ADR-0007, ADR-0005 | 🟡 |
| TR-oberflaeche-003 | EO L77–81, AC-16 L538, OQ-10 L595 | 17 sendet über `KommandoPort.kommando_senden`; dort vergibt der Kern bei der Annahmeprüfung die Eingriffs-ID. … | ADR-0007 | 🟡 |
| TR-oberflaeche-004 | EO L82, AC-17 L539 | 17 liest Zustand und Grund des Kerns über `LesesichtPort.kern_status`, nicht über den Spielstand. Ist der Kern… | ADR-0007 | 🟡 |
| TR-oberflaeche-005 | EO L87–88, AC-19 L541 | Prognose-Steuerung: 17 liefert Kandidaten (≤ 3) und meldet Öffnen, Schließen, Wahl und „Katalog neu lesen“. Ei… | ADR-0006 §2 — Verwerfen geregelt; Steuerweg (Port) offen, `architecture.md` Open Questions | ⚠️ |
| TR-oberflaeche-006 | EO L44, L108, AC-11 L533, AC-24 L546 | Der Sheet-Stapel hat höchstens 2 Ebenen und rückt nach. Bei jedem Öffnen, Wechsel, Höhenwechsel und Schließen … | ADR-0007 §1 L81 (offene Sheets als Darstellungszustand) | 🟡 Vertrag |
| TR-oberflaeche-007 | EO OQ-1 L586, AC-1 L520 | Der Web-Export muss die Safe-Area-Maße von iOS Safari und der Home-Screen-App liefern. Ohne sie stimmen `leist… | ADR-0007 (benannt, entschieden in späterer ADR) | ❌ geplant |
| TR-oberflaeche-008 | EO L322, AC-30 L555, OQ-2 L587 | Die Systemgeste Zurück wird abgefangen: in Ebene 2 wie „‹ Zurück“, in Ebene 1 wie Schließen, in Ruhe ohne Wirk… | ADR-0007 (benannt, entschieden in späterer ADR) | ❌ geplant |
| TR-oberflaeche-009 | EO L83, AC-18 L540 | Keine Bildschirmtastatur außer bei „Import als Text“. Beträge gehen über Stufen-Chips, Häfen über die Karte. | ADR-0007 (benannt, entschieden in späterer ADR) | ❌ geplant |
| TR-oberflaeche-010 | EO L434–435, AC-40 L574 | Eine Wahl ist im nächsten Bild sichtbar. Ein Sheet beginnt ≤ 33 ms nach dem Kartentreffer und fährt in 200 ms … | ADR-0007 | 🟡 |
| TR-oberflaeche-011 | EO L114, AC-26 L548 | Im Querformat liegt ein Vollbild-Hinweis über allem, und es gibt keine Eingabe. Sheets und Wahl bleiben erhalt… | geplant: Web-Plattform-Bündel (`architecture.md`, Später) | ❌ geplant |
| TR-oberflaeche-012 | EO L472, L594 (OQ-9) | Alle Texte laufen über Sprachschlüssel der besitzenden Systeme, die eigenen mit Präfix `eo_`. Ob der getrennte… | ADR-0007 | 🟡 |
| TR-prognose-001 | PG | Ein Lauf legt vom selben Stand einen Basis-Fork und je Kandidat einen Kandidaten-Fork an; das Kandidatenkomman… | ADR-0006 §2 (Z.95); ADR-0005 §7 (Z.177) | 🟡 |
| TR-prognose-002 | PG | Fork mit Ersatz-Seed: `prognose_seed` aus `zufall_wert` als reine Funktion, ohne Änderung von Zufallsindex ode… | ADR-0005 §5 (Z.155); ADR-0001 E4; ADR-0006 Z.158 | 🟡 |
| TR-prognose-003 | PG | Forks rechnen reihum Messpunkt für Messpunkt; kein Fork erreicht Messpunkt j+1, solange ein anderer j nicht er… | ADR-0006 §2 (Z.95) | 🟡 |
| TR-prognose-004 | PG | Messwert ist das Betriebsergebnis aus der Lesesicht von Wirtschaft im Fork, gelesen nach allen Ereignissen der… | ADR-0005 §7 (Z.194) | 🟡 |
| TR-prognose-005 | PG | Höchstens ein sichtbarer Lauf; Verwerfen beim Wechsel oder Schließen der Oberfläche, bei Pausiert und beim Rüc… | ADR-0006 §2 (Wartet nach Rückfall, Verwerfen beim Schließen) | 🟡 |
| TR-prognose-006 | PG | Abschluss: Nach Annahme einer Maßnahme mit eigenem Nachweis rechnen Kandidaten- und Basis-Fork bis 48 h weiter… | ADR-0006 §2 (Z.96), §4 (Z.134–135); ADR-0001 E4 (Z.202) | 🟡 |
| TR-prognose-007 | PG | Scheduling: Die Prognose rechnet nur in Live im vom Kern zugeteilten Budget, nach den Live-Ereignissen; intern… | ADR-0001 E3 (Z.148–153); ADR-0006 §1 | 🟡 |
| TR-prognose-008 | PG | Zeitbudget sichtbarer Lauf: erste Stufe < `prognose_erstanzeige_us` 100 ms; fertig nach ≤ 15,5 s Wand bzw. 3,2… | ADR-0003 | 🟡 |
| TR-prognose-009 | PG | Liefert eine Oberfläche Kandidaten außerhalb von Live, startet kein Fork; Zustand Wartet, Start beim Wechsel a… | ADR-0001 E3, Key Interfaces Z.263 (`kern_status()`) | 🟡 |
| TR-prognose-010 | PG | Ablage je Eingriffs-ID unter Schlüssel `prognose` mit eigener Version in den Verwaltungsdaten, außerhalb der P… | ADR-0006 §2 (Z.95), Guidelines Z.157; ADR-0005 Z.419 | 🟡 |
| TR-prognose-011 | PG | Nach dem Laden gibt es weder Lauf noch Abschluss; vorher laufende Abschlüsse sind „unvollständig“. Forks werde… | ADR-0006 §2 (Z.98), Alternative 3 | 🟡 |
| TR-prognose-012 | PG | Keine Wirkung nach außen: Log, Journal, Ereignisstrom, ID-Zähler, E und P des Hauptverlaufs unverändert, auch … | ADR-0008 | 🟡 |
| TR-prognose-013 | PG | Lesesichten: Stufe, „lohnt ab“, Laufzustand je Kandidat für die Oberflächen; stehende Strichelung je Eingriff … | ADR-0005 §3 (Z.112), §7 (Z.190) | 🟡 |
| TR-prognose-014 | PG | Alle Stellschrauben der Prognose sind Klasse B. Ladeprüfung gemeinsam mit Klasse A: Schwellen streng steigend,… | ADR-0004 | 🟡 |
| TR-schiffe-001 | schiffe | Schiff ist Stammobjekt mit Feldern, ohne Tag-Liste; Reise ist Bewegungsobjekt mit Zähler je Schiff, eine Überf… | ADR-0005 §2, ADR-0001 Entscheidung 5; nur in ADR-0005 §10 als „überholt“ genannt | 🟡 Vertrag |
| TR-schiffe-002 | schiffe | Zustandsmaschine mit sechs Zuständen. | ADR-0005 §2, §5 | 🟡 Vertrag |
| TR-schiffe-003 | schiffe | Ereignisarten `liegezeit_ende`, `abfahrt`, `ankunft`; keine Zufallsziehungen. Veraltete Ereignisse über `planu… | ADR-0005 | 🟡 |
| TR-schiffe-004 | schiffe | Kommandos `schiffszahl_setzen` und `schiff_anlegen`, Ablehnungsgründe in Reihenfolge, keine Teilzuteilung. Sta… | ADR-0005 | 🟡 |
| TR-schiffe-005 | schiffe | Zustandsschlüssel `schiffe` Version 1, Schiffe aufsteigend nach `quelle`, inkl. Zähler `wartezeit_kai_s` je Be… | ADR-0002 | 🟡 |
| TR-schiffe-006 | schiffe | Burst-Grenze des Kerns 7000 Ereignisse je Spielsekunde; Überschuss nach t+1, E steigt. Ein Schiff erzeugt ≤ 2 … | ADR-0001 Entscheidung 1 (Überlauf je Sekunde nach t + 1) | 🟡 |
| TR-schiffe-007 | schiffe | Gerätebudget iPhone 18 Pro/Safari: 7000 Ereignisse in ≤ 1000 ms Wanduhr, Kern bleibt Live, Rückstand < `live_r… | ADR-0008 | 🟡 |
| TR-schiffe-008 | schiffe | Render-Budget: 150 eigene fahrende Rümpfe mit Heckwelle ≥ 3564 Bilder/60 s, ≤ 36 Intervalle ≥ 33 ms, +≤ 1 Draw… | ADR-0003 §4/§5; ADR-0007 §5 — Bildbudget-Rahmen da; Zeichentechnik für 150 Rümpfe (≤ 1 Draw-Call) fehlt; Widerspruch W1. | ⚠️ |
| TR-schiffe-009 | schiffe | `flotte_max` 150 je Besitzer ist aus Ereignisbudget abgeleitet. | ADR-0005 | 🟡 |
| TR-schiffe-010 | schiffe | Lesesicht je Schiff, je Linie, je Besitzer, `zuteilung_vorschau` ohne Zustandsänderung. | ADR-0005 | 🟡 |
| TR-schiffe-011 | schiffe | Neue Regeldaten wirken erst ab nächster Reise/Liegezeit; geplante Ereignisse bleiben; `kapazitaet` kann unter … | ADR-0002 §9 Schritt 7 (Z.159); ADR-0004 §9 | 🟡 |
| TR-schiffe-012 | schiffe | Tippantwort ≤ 100 ms ohne Kommando; Karte ändert sich erst nach Journal-Bestätigung. | ADR-0007 §5 (Antwortbudget 100 ms), ADR-0008 §7 (Sonde) | 🟡 |
| TR-spielstand-001 | spielstand | Eigene IndexedDB-Datenbank mit drei Stores `klein`, `journal`, `plaetze`; Zugriff über `JavaScriptBridge`; Fak… | ADR-0002, ADR-0008 | 🟡 |
| TR-spielstand-002 | spielstand | Kanonisches Binärformat: Kopf `LWSS` + 10 int64-LE-Felder, Abschnitte nach UTF-8-Byte-Schlüssel; Wertbaum aus … | ADR-0002 | 🟡 |
| TR-spielstand-003 | spielstand | Bytegleicher Block für gleichen Zustand auf jedem Gerät, kein Bitverlust über 2^53. | ADR-0002 | 🟡 |
| TR-spielstand-004 | spielstand | Reservierte Eigenabschnitte `log`, `verwaltung`, `messung`, `einstieg`, `logbuch`; Build scheitert, wenn ein S… | ADR-0002 | 🟡 |
| TR-spielstand-005 | spielstand | Sicherungspunkte: Nachholen alle `nachhol_sicherung_s` + Ende; Live bei sichtbarem Tab nach `platz_takt_s` ode… | ADR-0002, ADR-0003 | 🟡 |
| TR-spielstand-006 | spielstand | Bestätigt nur bei `oncomplete`; Frist `platz_frist_ms` 5000 nur sichtbare Zeit → „nicht gesichert“, Transaktio… | ADR-0003, ADR-0002 | 🟡 |
| TR-spielstand-007 | spielstand | Generations-Wächter: jede Transaktion liest zuerst Wächterkopie/Generationseintrag im eigenen Store; höher → A… | ADR-0002 | 🟡 |
| TR-spielstand-008 | spielstand | Ladepipeline in fester Reihenfolge: Lader der Weltdaten prüft Regeldaten Klasse A und B gemeinsam, bei ungülti… | ADR-0002 | 🟡 |
| TR-spielstand-009 | spielstand | Migration je Abschnitt Schritt für Schritt; neuere Version oder unbekannter Schlüssel → „Bitte aktualisieren“;… | ADR-0002 | 🟡 |
| TR-spielstand-010 | spielstand | Datenprüfsumme über ganzen Block, gleiche Rechnung wie Kern-`pruefsumme`, aber eigener Wert; deckt auch halb g… | ADR-0002 | 🟡 |
| TR-spielstand-011 | spielstand | Log im Spielerbetrieb ab `log_beginn` gekürzt, `log_voll` für Golden-Run/CI; Log nicht in Simulations-Prüfsumm… | ADR-0002, ADR-0008 | 🟡 |
| TR-spielstand-012 | spielstand | Export `LWEX` aus gespeicherten Bytes, als Datei `linienwerk-JJJJ-MM-TT.lws` und Base64-Text; Rohexport ohne g… | ADR-0002 | 🟡 |
| TR-spielstand-013 | spielstand | Import: prüfen, auf Kopie laden, Vergleich, Ersetzen mit neuer Generation, zwei bestätigte Plätze, eine Journa… | ADR-0002 | 🟡 |
| TR-spielstand-014 | spielstand | Tab/App-Erkennung über `display-mode: standalone`, `persist` bis true in der App, Band „Probe im Browser“ im T… | ADR-0002 | 🟡 |
| TR-spielstand-015 | spielstand | Kodieren eines Platzes läuft im Hauptthread am Ereignisrand; Dauer Messgröße; über `c_max_us` des Kerns → Kodi… | ADR-0002 | 🟡 |
| TR-weltdaten-001 | weltdaten | Weltdaten zerfallen in Regeldaten und Darstellungsdaten. Zwei getrennte Datenpfade. | ADR-0004 | 🟡 |
| TR-weltdaten-002 | weltdaten | Weltdaten sind zur Laufzeit unveränderlich; Leser liefert Kopien/Readonly-Werte, Änderung einer Rückgabe änder… | ADR-0004, ADR-0005 | 🟡 |
| TR-weltdaten-003 | weltdaten | Stabile ganzzahlige Kennungen ab 1 für Region, Hafen, Schiffsklasse; nie wiederverwendet; Bauwerkzeug führt Li… | ADR-0004 | 🟡 |
| TR-weltdaten-004 | weltdaten | Geordnete Durchläufe: Listen aufsteigend nach Kennung, Distanzen nach; Lader sortiert, Dateireihenfolge bedeut… | ADR-0004, ADR-0005 | 🟡 |
| TR-weltdaten-005 | weltdaten | Alle Regeldaten-Zahlen sind Ganzzahlen mit fester Einheit/`skala`; 65.0 gilt als 65, 65.5 ungültig, nie runden… | ADR-0004 | 🟡 |
| TR-weltdaten-006 | weltdaten | Lade-Prüfung in fester Reihenfolge mit Fehlerarten `abdruck` … `distanz_tabelle`; ein Verstoß → kein Regeldate… | ADR-0002, ADR-0004 | 🟡 |
| TR-weltdaten-007 | weltdaten | Jeder Abschnitt der Regeldaten trägt einen eigenen Abdruck: SHA-256 über die kanonische Kodierung des Abschnit… | ADR-0004 | 🟡 |
| TR-weltdaten-008 | weltdaten | Bauwerkzeug prüft Toleranzband, Dreiecksregel, Land-Kollision, Knick, Hafenabstand, Referenzraum 390 × 844 dp;… | ADR-0004 | 🟡 |
| TR-weltdaten-009 | weltdaten | Fehlerhafte Darstellungsdaten blockieren die Simulation nicht: Leser liefert leere Bogenliste, Paar in `darste… | ADR-0004 | 🟡 |
| TR-weltdaten-010 | weltdaten | Namen nur als `name_key`; Texte gehören nicht zu Regeldaten/Abdruck; neue Sprachfassung braucht keine neue Ver… | ADR-0004 | 🟡 |
| TR-weltdaten-011 | weltdaten | Laufzeit der Regeldaten-Prüfung zählt zur Startzeit; ADR-0004 Abschnitt 8 setzt das Budget vorläufig auf ≤ 100… | ADR-0004 | 🟡 |
| TR-weltdaten-012 | weltdaten | Entfernte Kennung im Zustand eines Fachsystems → dieses System meldet „Migration gescheitert“; entfernte Kennu… | ADR-0004, ADR-0002 | 🟡 |
| TR-wirtschaft-001 | wirtschaft | Konto je Besitzer ≥ 1 als Stammobjekt mit `quelle` = besitzer · 2^23 +, der reservierten letzten Laufnummer; k… | ADR-0005 §6 (Z.166); ADR-0001 E5 | 🟡 |
| TR-wirtschaft-002 | wirtschaft | Geld int64 mit `skala_geld` 100; Sättigung bei ± mit Fehlerzähler; Lade-Wertebereiche garantieren überlauffrei… | ADR-0002 | 🟡 |
| TR-wirtschaft-003 | wirtschaft | Ereignis `stichtag` Phase 50, je Konto genau eins, 06:00/18:00 Weltzeit, Reihenfolge nach `quelle`; feste Schr… | ADR-0005 | 🟡 |
| TR-wirtschaft-004 | wirtschaft | Stichtag läuft identisch in Live, Nachholen, Fork, Kontrollverlauf; nach 101 Tagen 202 Stichtage je Konto nach… | ADR-0001 E3; ADR-0005 §5 (Z.150) — Gleiches Verhalten in allen Läufen getragen; Nachholen über 48 h (101 Tage) ohne Budget. | ⚠️ |
| TR-wirtschaft-005 | wirtschaft | Synchrone API: `kauf_pruefen` und `kauf_buchen` ohne Tags; `erloes_je_teu` reine Funktion ohne Fehlerzähler. D… | ADR-0005 | 🟡 |
| TR-wirtschaft-006 | wirtschaft | Kommandos `kredit_aufnehmen`, `kredit_tilgen` mit Ablehnungsgründen in Reihenfolge; Käufe sind keine Wirtschaf… | ADR-0005 §4 (Z.123) | 🟡 |
| TR-wirtschaft-007 | wirtschaft | Zustand `wirtschaft` Version 1: je Konto `kasse`, `schuld`, laufende Periode, Kaufmarken, Hauptbuch der letzte… | ADR-0002 | 🟡 |
| TR-wirtschaft-008 | wirtschaft | Betriebskosten lesen Flotte je Klasse aus der Lesesicht Schiffe am Stichtag; Kaufmarken müssen dazu passen, so… | ADR-0005 | 🟡 |
| TR-wirtschaft-009 | wirtschaft | Lesesicht je Konto für UI, Prognose, Nachweis. Stichtage erscheinen im Ereignisstrom. | ADR-0007 §3 (Inhalt des Ereignisstroms: `stichtag`) | 🟡 |
| TR-wirtschaft-010 | wirtschaft | Tippantwort ≤ 100 ms. | ADR-0007 §5 (Antwortbudget 100 ms), ADR-0008 §7 (Sonde) | 🟡 |
| TR-zeitraffer-001 | ZR L32, L92, AC-1 L407, AC-2 L408 | Ein Lauf beginnt nur auf das Kern-Signal „Öffnen“, das 16 über `LesesichtPort.kern_status` liest. Bei einer ne… | ADR-0007 §3 L97; Key Interfaces L163 (`oeffnen_seit`) | 🟡 |
| TR-zeitraffer-002 | ZR L20, L37–38, L40, L92, L269, F2 L127–140, AC-6 L412; SK Regel 24 L81, AC-80 L648 | 16 meldet sich über `EreignisstromPort.abonnieren` als Abnehmer an, meldet `t_lauf` je Bild mit `t_lauf_melden… | ADR-0007 | 🟡 |
| TR-zeitraffer-003 | ZR F1 L111–123, F6 L195–203, AC-3 L409 | Die Laufdauer `lauf_ms` liegt bei 2000 bis 5000 ms Wanduhr. `zeitraffer_us` = `lauf_ms`·1000 geht an den Kern,… | ADR-0007 §3 `abonnieren(zeitraffer_us)`; ADR-0001 Entscheidung 1 | 🟡 |
| TR-zeitraffer-004 | ZR F2 L139 | Das Produkt `abw_s · e_ms` braucht 64-Bit-Ganzzahl. Alle Formeln nutzen ganzzahlig `rund_div` und `ab_div`. | ADR-0001 L82; ADR-0005 L71; ADR-0008 §4 — Ganzzahl-Pflicht und Fließkomma-Scan gelten nur für den Kern; Darstellung und gemeinsame `rund_div`/`ab_div` ungeregelt. | ⚠️ |
| TR-zeitraffer-005 | ZR L39, F5 L180–189, AC-7 L413 | Fehlt die Scheibe, hält der Läufer, und nach 600 ms erscheint „Netz holt auf …“. Ab etwa 2,6 Tagen Abwesenheit… | ADR-0007 §3 (Pull mit Gegendruck); ADR-0005 §7 L189 („Netz holt auf“) | 🟡 |
| TR-zeitraffer-006 | ZR L41, AC-12 L421 | Ein Tipp beendet den Lauf sofort: Abmelden mit `EreignisstromPort.abmelden`, Puffer leer, Grenze `t_lauf` entf… | ADR-0007 | 🟡 |
| TR-zeitraffer-007 | ZR L64–70, F7 L209–224, AC-11 L417, AC-38 L459 | Der Spielstand-Abschnitt `logbuch` hält höchstens 128 Zeilen zu 16 B plus 32 B plus ein Kennzeichen „verworfen… | ADR-0005 §7 (Schreibweg) — Schnittstelle offen; neue Welt für `logbuch` ungeregelt | ⚠️ |
| TR-zeitraffer-008 | ZR L64, AC-13 L422 | Die Logbuch-Zeilen kommen aus den Kern-Zusammenfassungen, unabhängig vom Puffer. Zuschauen und Überspringen er… | ADR-0007 §3 (Logbuch aus Zusammenfassungen, byte-gleich) | 🟡 |
| TR-zeitraffer-009 | ZR AC-35 L456, OQ-8 L474 | Kein Bild des Laufs dauert länger als 33 ms. Das Kriterium ist vorläufig bis zum Zeitraffer-Spike; `wand_pct` … | ADR-0007 | 🟡 |
| TR-zeitraffer-010 | ZR L245–246, AC-22 L434, AC-28 L446 | Sichtbarkeit: Ist der Tab im Lauf kürzer als `besuch_pause_s` versteckt, ruhen Lauf-Uhr und Rechnen. Ist er lä… | ADR-0003 | 🟡 |
| TR-zeitraffer-011 | ZR L375, OQ-5 L471, AC-15 L424 | Reduzierte Bewegung kommt aus der Systemeinstellung oder einer Spiel-Option. Dann gibt es keinen Lauf und kein… | Web-Plattform-Bündel (`prefers-reduced-motion`, L210; ADR-0007 §8 L140) — Quelle der Einstellung ausdrücklich verschoben; Abmelden bei reduzierter Bewegung in ADR-0007 §3 L95. | ❌ geplant |
| TR-zeitraffer-012 | ZR L372–374, AC-34 L455 | Zugänglichkeit: Der Lauf-Satz wird genau einmal über eine Live-Region angesagt. Leertaste und Escape beenden d… | ADR-0007 | 🟡 |
