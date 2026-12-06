# Architektur-Review 2026-12-06

> Erstellt mit `/architecture-review` (Modus full). Mit dieser Review sind `docs/architecture/tr-registry.yaml` (241 feste IDs, die vorläufigen IDs der Baseline sind unverändert übernommen) und `docs/architecture/requirements-traceability.md` geschrieben.

Mode: full
Workflow: standard
Workflow-Overrides: Simulationskern, Prognose und Nachweis auf full
Engine: Godot 4.7.2 (GDScript, Web-Export, Compatibility, `thread_support=false`)
Stand: Commit cfb3d9f
GDDs Reviewed: 20 Approved-MVP-GDDs (über `docs/architecture/tr-baseline-vorlaeufig.md`), dazu `simulationskern.md`, `ki-reederei.md`, `brennpunkte-und-massnahmen.md`, `nachweis.md`, `investitionen-und-netzstile.md` direkt
ADRs Reviewed: 8 (ADR-0001 bis ADR-0008, alle Proposed)

Freshness check: RECEIPT: NONE — es gab keinen früheren Bericht. `docs/consistency-failures.md` existiert nicht und ist nicht gestempelt.

Reviewed-Content-Hash: docs/architecture/adr-0001-simulationskern.md 97b934733f617743212b0ac757e4f6980c98e307
Reviewed-Content-Hash: docs/architecture/adr-0002-spielstand-und-speicher-port.md ba90d93f46394f3f74b0a16d9541c229306d8f05
Reviewed-Content-Hash: docs/architecture/adr-0003-host-hauptschleife-web-plattform.md dfb7e29db55e2f626c86846a51e4ab78fccaf813
Reviewed-Content-Hash: docs/architecture/adr-0004-regeldaten-weltdaten-datenformat.md d7356ab745afbc560510736891bee38ad365f8b6
Reviewed-Content-Hash: docs/architecture/adr-0005-fachsystem-modulvertrag.md b94814c822f3fa21151787c7f0fa0396ce9476fb
Reviewed-Content-Hash: docs/architecture/adr-0006-prognose-nachweis-pipeline.md f670d23f378156b5a9c1f0a82abeca8ba3def381
Reviewed-Content-Hash: docs/architecture/adr-0007-darstellung-lesesichten-ereignisstrom.md 4664d9f5170f9869e6c977e6907f316609434e0c
Reviewed-Content-Hash: docs/architecture/adr-0008-test-und-messinfrastruktur.md 24beadb277d0066aeb7d5ef5d291030d0f4a4602
Reviewed-Content-Hash: design/gdd/brennpunkte-und-massnahmen.md 115e55c3b5c4241f257bd44bcd4d608c50bf89c8
Reviewed-Content-Hash: design/gdd/einstieg.md 4f6ee8164117042f4ba5b9cc6ffa7f782aa6a2e0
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
Reviewed-Content-Hash: design/gdd/reederei-identitaet.md 3ee95e0b13ec293384cae36ee9d4d0f699c9b409
Reviewed-Content-Hash: design/gdd/schiffe-und-reisen.md 64d3797453082e803188149d1377d368b459b977
Reviewed-Content-Hash: design/gdd/simulationskern.md e179f276c8c11b567fcb246676a6c97162c4bbc0
Reviewed-Content-Hash: design/gdd/spielstand.md 7aaa50a369eb4705fa2100c9a161f5f58ff91979
Reviewed-Content-Hash: design/gdd/systems-index.md 2cbafbca24bdddc09eb909d3dd3f6ada480cc1de
Reviewed-Content-Hash: design/gdd/test-messung.md 3871dba78946eb869d6859fb7630a87f36c657be
Reviewed-Content-Hash: design/gdd/weltdaten.md d8015b1fa331dc67452ea4367bfff523272430af
Reviewed-Content-Hash: design/gdd/wirtschaft-und-abrechnung.md 6bd05906edc42c00d21c4c56a703b9d7b660d6f9
Reviewed-Content-Hash: design/gdd/zeitraffer-rueckkehr-logbuch.md 0808e81428bc440a1d6cb23a936d3cd6d9982015
Reviewed-Content-Hash: docs/architecture/tr-registry.yaml 93c083bd722cfc7c6287b6566629e8a052b55842
Reviewed-Content-Hash: docs/architecture/tr-baseline-vorlaeufig.md 335842571fc19d663af259d7bc9baaf92ac7135f
Reviewed-Content-Hash: docs/architecture/architecture.md f61f167fc1945c36a21c69592584043cbb513420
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
Reviewed-Content-Hash: project.yaml 395f84beeaa39af1183d850e166f5a0a6c66c18f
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

Kein blockierender Konflikt, kein Zyklus, keine veraltete Engine-API. Die Architektur ist tragfähig, aber noch nicht abnahmereif:

1. **Alle 240 aktiven Anforderungen ruhen auf Proposed-ADRs.** Das begrenzt das Verdikt auf CONCERNS. Der Weg heraus ist festgelegt und wird hier nicht abgekürzt: ADR-0001 und ADR-0006 bleiben Proposed bis zur Messung an Prüfpunkt A, ADR-0003 bis zur Dauerlast an Prüfpunkt A, ADR-0002 bis zum WebKit-Rollback-Test (oder zur ausdrücklichen Risikoannahme). ADR-0004, ADR-0005, ADR-0007 und ADR-0008 brauchen die Freigabe des Nutzers.
2. **40 Anforderungen sind nur teilweise gedeckt**, 12 warten auf eine der geplanten späteren ADRs, **2 haben keine ADR und keine geplante**.
3. **Die beiden echten Lücken liegen in der Presentation-Schicht** (System Einstieg), nicht in Foundation oder Core. Deshalb ist das Verdikt nicht FAIL. TR-einstieg-005 berührt aber das Speicherverhalten der Foundation: ADR-0002 muss den Fall „IndexedDB fehlt“ aufnehmen, bevor sie Accepted wird.
4. **Vier bekannte und mehrere neu gefundene Widersprüche** zwischen GDD und ADR. Keiner ändert eine Entscheidung. Die vier bekannten sind mit diesem Commit im Wortlaut bereinigt (Freigabe des Nutzers vom 2026-12-06); die neuen stehen als Ergänzungen der ADRs unten.

## Rückverfolgung: Zusammenfassung

Quelle der Anforderungen: `docs/architecture/tr-baseline-vorlaeufig.md` (227 vorläufige TR-IDs) und ADR-0001 „GDD Requirements Addressed“ (TR-kern-001 bis -014). Zusammen 241 IDs, davon 1 entfallen (TR-investitionen-007, seit dff2672).

| Status | Anzahl | Bedeutung |
|---|---|---|
| 🟡 Gedeckt (Proposed) | 170 | Eine ADR nennt die Anforderung in „GDD Requirements Addressed“ oder in der Entscheidung, oder deckt sie dem Inhalt nach. |
| 🟡 Vertrag (Proposed) | 16 | Spielregel oder Datenform, die der Modulvertrag (ADR-0005) bzw. das Datenformat (ADR-0004) ohne eigene Entscheidung aufnimmt. |
| ⚠️ Teilweise | 40 | Grundlage vorhanden, ein Budget, ein Leseweg oder ein Sonderfall fehlt. |
| ❌ Geplant | 12 | Keine ADR; vorgesehen in „Web-Plattform-Bündel“, „Offline-Start/PWA“ oder „Text und Lokalisierung“ (`architecture.md`, Required ADRs → Später). |
| ❌ Lücke | 2 | Keine ADR, keine geplant. |
| entfallen | 1 | TR-investitionen-007 |
| **Summe aktiv** | **240** | |
| ✅ Accepted | 0 | |

**Vorgehen.** 119 der 227 Baseline-IDs nennen die ADRs ausdrücklich. Vier davon (TR-fracht-001, TR-schiffe-001, TR-liniennetz-001, TR-investitionen-007) stehen nur in ADR-0005 Abschnitt 10 als „insoweit überholt“; sie wurden neu bewertet. Die 108 nicht genannten IDs wurden am Inhalt der ADRs geprüft. Die Bewertung der Teile A, B und C haben zwei Lese-Agenten vorbereitet; die Lücken und die Widersprüche unten sind am Text nachgeprüft, wo es so vermerkt ist. Die vollständige Matrix steht im Anhang.

## Lücken ohne ADR (❌)

| TR | System | Anforderung | Vorschlag | Schicht | Engine-Risiko |
|---|---|---|---|---|---|
| TR-einstieg-005 | Einstieg | Fehlt IndexedDB (privates Fenster): Zustand „Ohne Speicher“, Dialog, Hinweisband, kein Gründungsblatt | In ADR-0002 aufnehmen: Ergebnis `nicht_verfuegbar` von `laden()` (Öffnen der Datenbank scheitert), kein Schreiben, Kern läuft ohne `SpeicherPort`-Bestätigung nicht an. Vor ADR-0002 Accepted. | Presentation (Speicherverhalten: Foundation) | HOCH (WebKit, privates Fenster ungeprüft) |
| TR-einstieg-010 | Einstieg | Text skaliert mit der Systemschrift bis 200 % | In das Web-Plattform-Bündel aufnehmen: Quelle der Systemschriftgröße im Web (CSS/`JavaScriptBridge`) und Weg in das Theme. | Presentation | MITTEL (`unverified`) |

**Geplant (12):** TR-karte-005, -009, -011; TR-oberflaeche-007, -008, -009; TR-identitaet-005, -006, -009; TR-einstieg-003, -004; TR-zeitraffer-011. Zoom und Gesten, Safe Area, Zurück-Geste, Tastatur, iOS-Erkennung und `prefers-reduced-motion` gehen in das Web-Plattform-Bündel, das Manifest in „Offline-Start, Service Worker und PWA-Manifest“, NFC und Casefolding in „Text und Lokalisierung“. TR-oberflaeche-011 (Querformat-Erkennung) steht als teilweise gedeckt in der Matrix, fehlt aber in der Liste des Bündels und ist dort nachzutragen.

## Teilweise gedeckt (⚠️): Schwerpunkte

Die 40 Zeilen stehen einzeln in der Matrix. Sie bündeln sich so:

- **Antwortzeit 100 ms auf Tippen** (TR-engpass-010, TR-fracht-011, TR-liniennetz-012, TR-wirtschaft-010, TR-schiffe-012, TR-brennpunkte-009): Der Leseweg ist gedeckt (ADR-0007), ein Budget mit Messweg nennt keine ADR. Vorschlag: eine Zeile in ADR-0007 Abschnitt 5 und eine Sonde in ADR-0008 Abschnitt 7.
- **Ereignisbudget je System und Überlauf je Sekunde** (TR-fracht-010, TR-ereignisse-010, TR-schiffe-006, TR-ereignisse-004, TR-wirtschaft-004): bewusst offen, Messung in der jeweiligen Story (Nutzerentscheidung vom 2026-11-24). Das Verschieben überzähliger Ereignisse nach t+1 regelt keine ADR; es gehört in ADR-0001 Entscheidung 1.
- **Inhalt des Ereignisstroms** (TR-wirtschaft-009, TR-ereignisse-009, TR-ki-011, TR-zeitraffer-003, -008): Der Mechanismus steht in ADR-0007 Abschnitt 3; welche Ereignisarten im Strom stehen und was die 6 Werte je Eintrag bedeuten, fehlt.
- **Eigene Abschnitte außerhalb der Prüfsumme** (TR-einstieg-006, TR-zeitraffer-007, TR-messung-003, -004): `einstieg`, `logbuch` und `messung` sind als Abschnitte eingeordnet, aber ADR-0005 und ADR-0007 geben der Darstellung keinen Schreibweg dorthin.
- **Lesewege, die in ADR-0005 Abschnitt 7 fehlen** (TR-nachweis-015, TR-investitionen-008, TR-einstieg-009): siehe Widersprüche W-B und W-C unten.
- **Prognose-Lauf und Oberfläche** (TR-prognose-005, TR-oberflaeche-005): Verwerfen beim Schließen der Oberfläche und der Zustand „Wartet“ nach einem Rückfall stehen nur im GDD.
- **Migration eines fehlenden oder zu neuen Abschnitts** (TR-ki-007, TR-messung-011): ADR-0002 Abschnitt 8 regelt die Kette n → n+1, nicht „Abschnitt fehlt“ und nicht „Abschnittsversion höher als Build“.
- **Einzelne**: TR-schiffe-008 (siehe W-D), TR-nachweis-003 und -004 (Messen am Zwischenstand, Sichern mitten im Nachholen), TR-identitaet-003 und -007, TR-karte-012 (Zeichenordnung, Test-Seam fehlt), TR-messung-007, -008, -009, TR-oberflaeche-011, TR-zeitraffer-004, TR-einstieg-001, -002.

## Die vier bekannten Widersprüche aus der TR-Pflege

### 1. Brennpunkte Regel 1: Zeitpunkt der Eingriffs-ID

- **Befund.** `brennpunkte-und-massnahmen.md` Z.31: „Jede Maßnahme trägt genau eine eigene Eingriffs-ID, die der Kern **bei der Prüfung** vormerkt.“ „Prüfung“ lässt sich als `kommando_pruefen` lesen. Dasselbe GDD sagt in Z.106: „der Kern vergibt die Eingriffs-ID bei der Annahme in `kommando_senden`; `kommando_pruefen` vergibt keine (Regel 1)“. Kern Regel 11 (`simulationskern.md` Z.56): Besteht das Kommando die Prüfung, merkt der Kern Log-Index und Eingriffs-ID vor; angenommen ist es erst mit der Bestätigung, verfällt bei `nicht_gesichert`. ADR-0001 Entscheidung 5 und das Änderungsprotokoll der Baseline (TR-brennpunkte-001) folgen Regel 11.
- **Wirkung.** Keine auf die Entscheidung. Wer nur Regel 1 liest, erwartet eine ID aus `kommando_pruefen`; Z.106 verweist auf Regel 1 als Quelle für das Gegenteil.
- **Auflösung — umgesetzt** mit Freigabe des Nutzers vom 2026-12-06. Z.31, Teilsatz ersetzt:
  - alt: „…, die der Kern bei der Prüfung vormerkt (Simulationskern Regeln 11 und 15; …)“
  - neu: „…, die der Kern in `kommando_senden` vormerkt, wenn das Kommando dort die Prüfung besteht, und mit der Bestätigung vergibt; `kommando_pruefen` vergibt keine (Simulationskern Regeln 11 und 15; …)“

### 2. KI-Zug: Teilen und Messgröße

Zwei getrennte Punkte.

**(a) Messgröße.**
- `ki-reederei.md` Z.284: „Liegt `ki_zug_us` über `c_max_us`, ist das ein Befund“ (Einzelwert). AC-45 (Z.536) verlangt beides: 99. Perzentil unter `c_max_us` **und** kein einzelner Zug über `c_max_us`.
- ADR-0005 Abschnitt 11, Absatz „KI-Zug“: Befund, wenn das **99. Perzentil** über `c_max_us` liegt. Derselbe Abschnitt, letzter Absatz: Ein Ereignis mit **Maximum** über `c_max_us` fällt im Messbau durch.
- Die Scheibengarantie (Kern Z.289: höchstens `scheiben_budget_us` + `c_max_us`) gilt für jedes einzelne Ereignis. Der Absatz „KI-Zug“ in ADR-0005 ist damit der Ausreißer. Das ist zugleich Konflikt K1 unten.
- **Auflösung — umgesetzt** mit Freigabe des Nutzers vom 2026-12-06 (ADR bleibt Proposed). ADR-0005 Abschnitt 11, Absatz „KI-Zug“:
  - alt: „Ein 99. Perzentil von `ki_zug_us` über `c_max_us` ist ein Befund für den `technical-director`.“
  - neu: „Ein einzelner Zug mit `ki_zug_us` über `c_max_us` ist ein Befund für den `technical-director` (das Maximum zählt, weil die Scheibengarantie je Ereignis gilt). Ein 99. Perzentil zwischen 380 µs und `c_max_us` ist eine Warnung im Messbau.“
  - Die GDD bleibt dazu unverändert; AC-45 erfüllt die neue Fassung schon.

**(b) Teilen.**
- `ki-reederei.md` Z.284: „Die KI teilt ihren Zug nicht in Teile. … Eine automatische Änderung gibt es nicht.“ Z.560 (Open Question 9): „die KI … teilt den Zug nicht“.
- ADR-0005 Abschnitt 11: Im MVP wird **nicht vorsorglich** geteilt; erst ein Befund löst die Entscheidung des `technical-director` aus, und ein wirksames Gegenmittel wäre das Teilen. `architecture.md` führt das schon als GDD-Folge-Änderung („über `c_max_us` entscheidet `technical-director` (möglich: Teilen des Zugs, ADR-0005)“); mit dff2672 wurde nur die Schwelle nachgezogen, nicht dieser Teil.
- **Auflösung — umgesetzt** mit Freigabe des Nutzers vom 2026-12-06.
  - Z.284, alt: „Die KI teilt ihren Zug nicht in Teile.“ — neu: „Die KI teilt ihren Zug im MVP nicht vorsorglich in Teile. Nach einem Befund entscheidet der `technical-director`, ob der Zug geteilt wird (ADR-0005 Abschnitt 11); das bräuchte ein neues Zustandsfeld in `ki` und eine Änderung der Regeln 3 und 4.“
  - Z.560, alt: „…; die KI verteilt ihre Arbeit über ihren bestehenden Takt und teilt den Zug nicht (Formulas).“ — neu: „…; im MVP teilt die KI den Zug nicht vorsorglich, nach einem Befund entscheidet der `technical-director` (Formulas, ADR-0005 Abschnitt 11).“
  - „Eine automatische Änderung gibt es nicht.“ bleibt stehen; es stimmt mit der ADR überein.

### 3. Nachweis Open Question 8 ist erledigt

- **Befund.** `nachweis.md` Z.745 (OQ 8): „Offen bleibt der Nachzug in Investitionen und Netzstile: Das angenommene Kommando muss den gebuchten Preis tragen.“ Seit cfb3d9f tragen `linie_kaufen` und `kai_kaufen` den Kaufpreis in den Nutzdaten und lehnen mit `preis_abweichend` ab (`investitionen-und-netzstile.md` Z.76–77; TR-investitionen-014, AC-27). `linie_aufloesen` ist kostenlos. `schiff_kaufen` und `region_erschliessen` tragen ID 0 und bekommen keinen Nachweis. Damit trägt jedes Kommando mit Nachweis-Eintrag und Preis den Preis selbst.
- **Auflösung — umgesetzt** mit Freigabe des Nutzers vom 2026-12-06. Schluss von OQ 8 ersetzt (der erste Satz war schon durchgestrichen):
  - alt: „Offen bleibt der Nachzug in Investitionen und Netzstile: Das angenommene Kommando muss den gebuchten Preis tragen.“
  - neu: „Der Nachzug in Investitionen und Netzstile ist erledigt (cfb3d9f): `linie_kaufen` und `kai_kaufen` tragen den Kaufpreis in den Nutzdaten, abweichend gilt `preis_abweichend` (Investitionen und Netzstile, Kommandotabelle, AC-27).“
- Nicht zu verwechseln mit Prognose OQ 8 (Rechenreihenfolge), die ADR-0006 beantwortet.

### 4. Abschnitte „Widersprüche und offene Punkte“ der Baseline tragen den Stand vom 2026-11-23

- **Befund.** Kopf der Baseline (Z.6) sagt selbst, dass diese Abschnitte nicht nachgepflegt sind. 55 Punkte stehen dort, viele sind inzwischen entschieden.
- **Auflösung — umgesetzt** mit Freigabe des Nutzers vom 2026-12-06. Den Text der Abschnitte nicht umschreiben; er ist die Begründung, aus der die ADRs entstanden. Stattdessen (a) die Statustabelle unten als maßgeblichen Stand führen und (b) unter jede der drei Überschriften einen Satz setzen: „Stand 2026-11-23, nicht nachgepflegt. Den aktuellen Stand je Punkt führt `docs/architecture/architecture-review-2026-12-06.md`, Abschnitt ‚Stand der Baseline-Widersprüche‘.“ Beide Teile sind umgesetzt.

### Stand der Baseline-Widersprüche

Geprüft gegen ADRs und GDDs auf cfb3d9f; „nicht nachgeprüft“ heißt: aus ADR-Text abgeleitet, GDD-Stelle nicht gelesen.

| Punkt | Stand | Wo |
|---|---|---|
| F1 Fork und Wegplan | entschieden | ADR-0005 §2 (abgeleitete Objekte geteilt), `architecture.md` Datenfluss 5 |
| F2 Signale als Aufrufe | entschieden | ADR-0005 §8 |
| F3 Post-Load-Reihenfolge | entschieden | ADR-0002 §9 (11 Schritte) |
| F4 Redundanter Zustand | entschieden | ADR-0005 Invarianten über Systemgrenzen |
| F5 Engpass: Kern-Status, Kai ohne `quelle` | erledigt | dff2672; „In Review“ steht nicht mehr in `engpass-und-grundsaetze.md`; TR-engpass-001 |
| F6 Engpass: veraltete Nachzug-Vermerke | erledigt laut GDD-Folge-Änderungen (dff2672), nicht nachgeprüft | `architecture.md` GDD-Folge „veraltete Vermerke“ |
| F7 Spielstand: Bidirektionalität | wie F6 | wie F6 |
| F8 Weltdaten: offene Querverweise | wie F6 | wie F6 |
| F9 Datenformat | entschieden | ADR-0004 §2, §3 |
| F10 Startbudget Regeldaten | entschieden vorläufig (≤ 100 ms), Messung in der Story | ADR-0004 §8 |
| F11 Ereignisbudget je System | offen, Messung in der Story (Nutzer 2026-11-24) | `architecture.md` Open Questions |
| F12 Schwellen AC-61/62 | offen bis Messung | ADR-0008 §7 |
| F13 Kodieren des Platzes | entschieden (am Ereignisrand, notfalls in Scheiben), Messung in der Story | ADR-0002 §10 |
| F14 Budget nachgeholter Stichtage | offen, Messung in der Story | `architecture.md` Open Questions; TR-wirtschaft-004 ⚠️ |
| F15 WebKit-Rollback | offen; Bedingung für ADR-0002 Accepted | ADR-0002 Status |
| F16 Journal ohne harte Grenze | entschieden (zählen und protokollieren, Nutzer 2026-11-13) | `architecture.md` GDD-Folge |
| F17 `scripting.md` fehlt, Base64 | offen | Engine-Befund E5 |
| F18 Wirtschaft `kasse_neu_ab` / `neu_ab_s` | offen, Wortlaut | `wirtschaft-und-abrechnung.md` Z.100 nennt `neu_ab_s` weiter nicht, Z.338 schon |
| F19 Phasenplan zentral | entschieden | ADR-0005 §5 |
| E-W1 Kontrollverläufe neben Live | entschieden (Nachweis-Vorlauf) | ADR-0001 Entscheidung 3, ADR-0006 |
| E-W2 Fortsetzen oder Neustart | entschieden (Neustart ab Zwischenstand) | ADR-0006; GDD-Folge Kern Z.422 |
| E-W3 Kosten je Kontrollverlauf | offen bis Prüfpunkt A | Messliste |
| E-W4 Unteilbarer KI-Zug | erledigt | ADR-0005 §11; Widerspruch 2, umgesetzt |
| E-W5 Erstanzeige der Prognose | entschieden (Rangfolge), Laufzeit an A | ADR-0001 Entscheidung 3 |
| E-W6 Speicher der Zustandskopien | teilweise: ADR-0001 zählt 15 Zustände (≈ 6,6 MB), ADR-0006 14 (≈ 6,2 MB); Messung Prüfpunkt C | Konflikt K4 |
| E-W7 Rückfall Live → Nachholen | entschieden (Prognose verworfen) | ADR-0001, ADR-0006; „Wartet“ fehlt (W-A) |
| E-W8 Klasse der Brennpunkt-Stellschrauben | entschieden (Klasse B) | TR-brennpunkte-010, dff2672 |
| E-W9 Kreuzprüfungen A gegen B | entschieden | ADR-0004 §6 (INV-1 bis INV-3) |
| E-W10 Fehlerzähler F gegen E | entschieden | ADR-0005 §13 |
| E-W11 Kern-Schnittstellentabelle | entschieden, GDD nachgezogen | ADR-0005, dff2672 |
| E-W12 Preis je Kauf | erledigt | ADR-0006, cfb3d9f; Widerspruch 3 |
| E-W13 Kaufpreis im Kontrollverlauf | keine Architektur-Folge | — |
| E-W14 Besuchsgrenze | entschieden | ADR-0005 §7 (Log-Lesesicht) |
| E-W15 Regeldatenwechsel | entschieden | ADR-0006 Z.129 |
| A-W1 Oberfläche sendet | entschieden | `architecture.md` A9, ADR-0005 §7 |
| A-W2 Zeitraffer und Kern | entschieden | ADR-0007 §3 (`EreignisstromPort`); `zeitraffer_us` fehlt (W-E) |
| A-W3 Test-Messung liest Log | entschieden | ADR-0007 §4 (`log_lesen`) |
| A-W4 Tastatur | geplant | Web-Plattform-Bündel |
| A-W5 Veraltete Status-Angaben | erledigt laut GDD-Folge, nicht nachgeprüft | dff2672 |
| A-W6 Render-on-Demand gegen Rechnen je Bild | entschieden | ADR-0003 §5 |
| A-W7 Geräteangabe | geplant | Web-Plattform-Bündel (iOS-Erkennung) |
| O1 Web-Plattform-Bündel | geplant | `architecture.md` Später |
| O2 Frame-Budget | entschieden (`platzwahl_bild_us`), Messung beim Bau | ADR-0007 §6 |
| O3 Zeitraffer-Spike fehlt | offen | — |
| O4 Wartezeit Kontrollverläufe | offen bis Prüfpunkt A | Messliste |
| O5 Journal-Latenz | offen, Messung | — |
| O6 Threads | entschieden (Single-Thread) | ADR-0003 |
| O7 Speicher-Budget | offen bis Prüfpunkt C (`project.yaml` 512 MB) | `architecture.md` Open Questions |
| O8 Persistenz-Pfad | entschieden | ADR-0002 |
| O9 Sichern beim Verlassen | entschieden (Sicherungspunkte, kein `pagehide`) | ADR-0002 §3, ADR-0003 §6 |
| O10 Unicode | geplant | „Text und Lokalisierung“ |
| O11 Eingabe-Hoheit | entschieden | ADR-0007 §7 (`EingabeSperre`) |
| O12 Ladezeit und Offline | Ladezeit aus `project.yaml`; Offline geplant | ADR-0002, „Offline-Start/PWA“ |
| O13 Einstieg OQ-8 | erledigt | `einstieg.md` Z.179 („OQ-8 beantwortet“) |
| O14 Scheduler | entschieden | ADR-0001 Entscheidung 3, ADR-0006 |

## Weitere Widersprüche zwischen Anforderung und ADR

Am Text nachgeprüft:

- **W-A Prognose „Wartet“ nach Rückfall.** TR-prognose-005 und Prognose Z.84–85: Nach einem Rückfall bei offener Oberfläche bleiben die Kandidaten, der Lauf geht nach Wartet. ADR-0001 Z.165 und ADR-0006 Z.97 sagen nur „verworfen“. Kein Gegensatz in der Sache, aber die ADRs lassen den Zustand offen. Vorschlag: Satz in ADR-0006 §2 ergänzen.
- **W-B Nachweis liest die Prognose-Ablage.** `nachweis.md` Regel 6 (Z.55): Der Nachweis liest die Erwartung beim Fertigstellen aus der Ablage der Prognose. ADR-0005 §7 (Leseweg-Tabelle, Zeile Nachweis) enthält die Ablage nicht; nur die Test-Messung darf sie lesen. Vorschlag: „Prognose-Ablage“ in die Zeile Nachweis der Tabelle in ADR-0005 §7.
- **W-C `kauf_vorpruefen` hat keinen Aufrufweg.** `investitionen-und-netzstile.md` Z.49 und Z.105, `ki-reederei.md` Z.38 und Z.94: Oberfläche und KI rufen `kauf_vorpruefen`. ADR-0005 §7 und §8 kennen den Aufruf nicht; ADR-0008 Z.157 nennt ihn nur als Testprotokoll. Vorschlag: `kauf_vorpruefen` als wirkungsfreie Abfrage der Investitionen-Lesesicht in ADR-0005 §7 aufnehmen (für KI und Oberfläche).
- **W-D Bildrate der Rümpfe.** TR-schiffe-008 (Schiffe AC-62): 150 fahrende Rümpfe mit Heckwelle ≥ 3 564 Bilder in 60 s. ADR-0007 §5 zeichnet im Leerlauf mit eigenem fahrenden Rumpf nur mit `welle_fps`. Die AC misst also nur dann, was sie meint, wenn der Testaufbau dauerhaft zeichnen lässt (Ziehen oder erzwungenes Zeichnen). Vorschlag: In ADR-0007 §5 festhalten, dass AC-62 die Zeichen-Fähigkeit bei erzwungenem Zeichnen misst, nicht die Leerlauf-Rate.
- **W-E `zeitraffer_us` erreicht den Kern nicht.** Kern Z.369 und Z.458: `ereignis_puffer` hängt an `zeitraffer_us`, der Zeitraffer gibt ihn an den Kern. ADR-0007 Z.166 (`abonnieren() -> bool`) hat keinen Parameter dafür. Vorschlag: `abonnieren(zeitraffer_us: int) -> bool` in ADR-0007 §3 und ADR-0001.

Von den Lese-Agenten gemeldet, nicht nachgeprüft:

- TR-nachweis-017 nennt den Hinweis vor dem Bestätigen eine Nutzerentscheidung vom 2026-12-06; ADR-0006 Z.122 und ADR-0001 Z.161 nennen ihn noch „optionale GDD-Folge-Änderung“.
- TR-ki-007 verlangt bei fehlendem Abschnitt `ki` eine Migration auf den Startzustand; ADR-0002 Z.157 („Ein Abschnitt scheitert, alles scheitert“) regelt den fehlenden Abschnitt nicht.
- TR-einstieg-001 sagt „Ladezeit-Vorgabe fehlt“, ADR-0002 Z.70 und ADR-0005 Z.465 nennen `project.yaml` (1000/3000 ms). Die TR ist veraltet.
- TR-identitaet-002/003: `identitaet_lesen()` soll den Hex-Wert aus den Darstellungsdaten liefern; ADR-0004 Z.131 übergibt den Leser `Darstellung` nicht an den Kern.
- TR-einstieg-003: Der Host erkennt Tab oder App; ADR-0002 §1 lässt den Spielstand-Adapter `display-mode` abfragen, ADR-0003 §2 macht den Host zum einzigen Ort für Plattformcode.
- TR-einstieg-009: Einstieg liest `schliessen_*_ms` aus der Regeldatei des Nachweises; ADR-0005 Z.197 erlaubt ihm nur Lesesichten und Kern-Status.
- TR-zeitraffer-005: Die Halt-Rechnung (ZR F5) kennt den Nachweis-Vorlauf (ADR-0001 Z.143) nicht; der Halt kann je Öffnen bis zu 2 s länger dauern.

## Konflikte zwischen ADRs

Keine Konflikte über Datenbesitz, Zustandshoheit oder Abhängigkeitszyklen. Die Ports (`KommandoPort`, `LesesichtPort`, `EreignisstromPort`, `SpeicherPort`, `UhrPort`, `ScheibenPort`) sind in ADR-0001, ADR-0002, ADR-0003, ADR-0005 und ADR-0007 gleich benannt und gleich zugeordnet. Gefunden wurden ein Regelkonflikt (K1), zwei Abweichungen im Wortlaut (K2, K3) und eine doppelte Zählung (K4).

**K1 — ADR-0005 in sich: Befund-Metrik des KI-Zugs (Typ: Performance).**
- ADR-0005 Abschnitt 11, Absatz „KI-Zug“: Ein **99. Perzentil** von `ki_zug_us` über `c_max_us` ist ein Befund.
- ADR-0005 Abschnitt 11, letzter Absatz: Ein Ereignis mit **Maximum** über `c_max_us` fällt im Messbau durch.
- Wirkung: Ein einzelner Ausreißer-Zug über `c_max_us` bei einem 99. Perzentil darunter fällt im Messbau durch, ist aber kein Befund für den `technical-director`. Die Scheibengarantie (Kern Z.289) gilt je Ereignis, nicht im Mittel.
- Auflösung: siehe Widerspruch 2 (a), umgesetzt.

**K2 — ADR-0001 Abdeckungstabelle gegen ADR-0001 Entscheidung 3 und `architecture.md` (Typ: Wortlaut).**
- ADR-0001 Z.35 (Zeile S2-b): „Rangfolge Live → Prognose → Kontrollverlauf“.
- ADR-0001 Z.148–152 und `architecture.md` (Entscheidungen, S2-b): Live → Nachweis-Vorlauf → Prognose → Kontrollverlauf, mit Mindestanteil `kontroll_anteil_min`.
- Wirkung: keine auf den Bau, die Entscheidung ist eindeutig. Die Kurzzeile kann aber falsch zitiert werden.
- Auflösung: Zeile S2-b in ADR-0001 Z.35 auf den Wortlaut von Entscheidung 3 angleichen. Status bleibt Proposed.

**K3 — `architecture.md` Datenfluss gegen ADR-0003 und ADR-0007 (Typ: Muster).**
- `architecture.md`, Datenfluss 1: „Leerlauf: keine Rechenarbeit offen → low_processor_mode an“.
- ADR-0003 Z.115 und ADR-0007 Z.106: `low_processor_mode` bleibt **dauerhaft** an; der Host steuert die Rate über `Engine.max_fps`.
- Wirkung: Wer nach `architecture.md` baut, schaltet den Modus um. ADR-0003 Z.120 sieht das Umschalten nur als Rückfallregel vor, wenn Prüfung (1) scheitert.
- Auflösung: Zeile in `architecture.md` ändern zu „`low_processor_mode` dauerhaft an; Leerlauf → `Engine.max_fps = leerlauf_takt_fps` (ADR-0003)“.

**K4 — ADR-0001 gegen ADR-0006: Zahl der gleichzeitigen Zustände (Typ: Performance).** ADR-0001 Z.205 zählt 15 Zustände mit rund 6,6 MB, ADR-0006 Z.133–139 14 mit rund 6,2 MB. Beide liegen weit unter 512 MB; die Zählung soll trotzdem eine sein. Vorschlag: ADR-0006 verweist auf die Zählung in ADR-0001.

## ADR-Abhängigkeiten

Ausgabe von `.claude/scripts/adr-dep-graph.sh`: 8 ADRs, 17 Kanten, kein `CYCLE`, kein `NO_DEPS_SECTION`, kein `UNFILLED_DEPS`.

Reihenfolge (`ORDER`): ADR-0001, ADR-0004, ADR-0002, ADR-0005, ADR-0003, ADR-0006, ADR-0007, ADR-0008.

| Stufe | ADR | hängt ab von |
|---|---|---|
| Fundament | ADR-0001 Simulationskern | — |
| 2 | ADR-0004 Regeldaten | 0001 |
| 3 | ADR-0002 Spielstand | 0001, 0004 |
| 3 | ADR-0005 Modulvertrag | 0001, 0004 |
| 4 | ADR-0003 Host | 0001, 0002, 0004 |
| 4 | ADR-0006 Prognose/Nachweis | 0001, 0002 |
| 5 | ADR-0007 Darstellung | 0001, 0002, 0003, 0005 |
| 5 | ADR-0008 Test/Messung | 0001, 0002, 0003 |

⚠️ Alle Abhängigkeiten zeigen auf ADRs mit Status Proposed. Die Wurzel ADR-0001 wird erst an Prüfpunkt A Accepted; damit kann keine ADR vorher Accepted werden, ohne auf einem Proposed-Fundament zu stehen. Das ist die bekannte, vom Nutzer am 2026-11-23 gewählte Reihenfolge (Bau bis Prüfpunkt A auf dem Entwurf), kein neuer Befund.

## Engine-Kompatibilität (Godot 4.7.2)

- ADRs mit Abschnitt „Engine Compatibility“: 8 von 8.
- Versionsangabe: alle acht nennen Godot 4.7.2. Keine veraltete Version.
- Veraltete APIs (`deprecated-apis.md`): keine ADR nutzt eine. ADR-0007 nutzt bereits die neuen Formen (`AccessibilityServer.AccessibilityLiveMode`, `DEVICE_ID_MOUSE`/`DEVICE_ID_KEYBOARD`).
- Post-Cutoff-APIs: `@abstract` (4.5; ADR-0001 bis 0006, 0008), typisierte Rückgaben bei Überschreibungen (4.7), Packed-Array-Elementschreiben ohne Setter (4.7), Eingabe-Geräte-IDs (4.7), doppelter Fokus (4.6), `accessibility_live` (4.7). Keine zwei ADRs treffen widersprüchliche Annahmen zur selben API.

**Engine-Befunde**

| Nr. | ADR | Befund | Quelle |
|---|---|---|---|
| E1 | ADR-0001 Z.55, Z.328; `architecture.md` (Wissenslücken, Zeile GDScript) | Die Packed-Array-Setter-Änderung wird als „4.5+“ datiert. Die Referenz führt sie unter 4.6 → 4.7. ADR-0005 Z.353 sagt richtig „seit 4.7“. Keine Wirkung auf den Bau, weil 4.7.2 gepinnt ist; die Gegenmaßnahme (keine Setter-Logik an Zustandsfeldern) gilt so oder so. | `breaking-changes.md` Abschnitt 4.6 → 4.7 |
| E2 | ADR-0007 Z.37 | Die Zahlenwerte `DEVICE_ID_MOUSE` (32) und `DEVICE_ID_KEYBOARD` (16) stehen nicht in der Referenz. Der Code soll nur die Konstanten oder den Ereignistyp vergleichen, nie die Zahl. | `breaking-changes.md` Z.24, `modules/input.md` Z.9; Zahlen `unverified` |
| E3 | ADR-0007 Z.37 | `Control.grab_focus(hide_focus)`, `Control.has_focus(ignore_hidden_focus)` und `Control.focus_behavior_recursive` stehen nicht in der Referenz. Die Referenz sagt nur, dass `grab_focus()` in 4.6 nur den Tastatur-/Gamepad-Fokus setzt. ADR-0007 führt die Prüfung (3) bereits als „zu prüfen“. | `modules/ui.md` Z.49–90; Signaturen `unverified` |
| E4 | ADR-0003 | `Engine.max_fps` im Web und `_process`-Takt mit `low_processor_mode` sind ungeprüft; ADR-0003 führt das selbst als „zu prüfen“ mit Rückfallregel. Belegt ist nur das Zeichenverhalten (2 Bilder/s Leerlauf, 60 beim Ziehen). | `modules/web-export.md` Z.145 |
| E5 | ADR-0002, ADR-0004 | Übergabe `PackedByteArray` GDScript → JS, Base64-Auffüllung, `JSON.parse` liefert Strings unverändert: alles als „zu prüfen“ geführt. `modules/scripting.md` fehlt weiter (Baseline Fundament Punkt 17). | `modules/web-export.md`; `unverified` |
| E6 | (spätere PWA-ADR) | Godots PWA-Option setzt COOP/COEP-Header, solange „Enable Cross Origin Isolation Headers“ nicht aus ist. Das ist für den Single-Thread-Export unnötig; die spätere ADR „Offline-Start, Service Worker und PWA-Manifest“ soll das ausdrücklich entscheiden. | `modules/web-export.md` Z.140–144 |

**Blick des Engine-Spezialisten** (`lens-engine.md`, Abschnitt Godot): Der Kern ist `RefCounted` ohne Knoten, ohne Autoload-Zustand und ohne `Time`/`OS` (ADR-0001, ADR-0005); Regeldaten liegen als Dateien statt im Code (ADR-0004); Lesesichten statt `get_node()`-Pfaden (ADR-0007); keine Physik-Knoten, keine Timer-Knoten je Objekt, Ereigniswarteschlange statt `_process`-Logik je Objekt. Kein Anti-Muster gefunden. Ein Hinweis: Die Signale `kommando_bestaetigt`/`kommando_abgelehnt` hängen an einem `RefCounted`-Port. Wer sie mit einem `Node` verbindet, muss beim Freigeben des Knotens trennen; das ist Godot-Praxis, keine API-Frage.

**GDD-Revisionsvermerke (Architektur → Design):** keine. Kein Engine-Befund mit hohem Risiko widerspricht einer GDD-Annahme; die offenen Prüfungen (E4, E5) sind in den ADRs mit Rückfallregeln versehen. Der Systemindex bleibt unverändert.


## Strukturelle Befunde

- **Unnummerierte TR-Verweise.** ADR-0006 „GDD Requirements Addressed“ nennt nur „TR-prognose (provisional)“ ohne Nummer; ADR-0001 hat drei Zeilen „TR-nachweis (…)“, „TR-prognose (…)“, „TR-ki (…)“ ohne Nummer. Diese Review ordnet sie in der Matrix nach Inhalt zu. Vorschlag: Beim nächsten Bearbeiten der ADRs die Nummern eintragen (betroffen sind vor allem TR-prognose-001 bis -013 und TR-nachweis-002 bis -017).
- **`architecture.md` veraltet.** „Technical Requirements Baseline“ nennt 224 vorläufige und zusammen 238 IDs; es sind 227 und 241 (davon 1 entfallen). „Last Updated“ steht auf 2026-11-23. Dazu Konflikt K3 (Leerlaufmodus).

## Abdeckung von `architecture.md`

- Alle 20 MVP-Systeme aus `systems-index.md` stehen in der Schichtenkarte und in Module Ownership. Keine verwaiste Architektur.
- Die Datenflüsse decken Kommando, Laden, Sichern, Fork, Ereignisstrom und Messung. Es fehlen: der Aufrufweg `kauf_vorpruefen` (W-B/W-C) und der Schreibweg der Darstellung in `einstieg`, `logbuch` und `messung`.
- Die Grenzen (Ports) tragen alle Schreibwege; Lesewege siehe W-B und W-C.

## Was vor Accepted in die ADRs gehört

Nach Schicht, Fundament zuerst. Keine neue ADR ist nötig; alle Punkte sind Ergänzungen bestehender ADRs, außer den beiden Plattform-Punkten.

1. **ADR-0002:** Fall „IndexedDB fehlt“ (TR-einstieg-005); fehlender Abschnitt und zu neue Abschnittsversion (TR-ki-007, TR-messung-011).
2. **ADR-0001:** Überlauf je Sekunde nach t+1 (TR-schiffe-006, TR-ereignisse-004); `zeitraffer_us` beim Abonnieren (W-E); Zeile S2-b angleichen (K2).
3. **ADR-0005:** Lesewege Prognose-Ablage und `kauf_vorpruefen` (W-B, W-C); Schreibweg in `einstieg`, `logbuch`, `messung`.
4. **ADR-0006:** Zustand „Wartet“ nach Rückfall und Verwerfen beim Schließen (W-A, TR-oberflaeche-005); TR-Nummern eintragen; Zählung der Zustände auf ADR-0001 verweisen (K4).
5. **ADR-0007:** Port-Signatur mit `zeitraffer_us`; Inhalt des Ereignisstroms; 100-ms-Antwortbudget; Messweise von Schiffe AC-62.
6. **Später-ADRs:** Web-Plattform-Bündel um Schriftskalierung (TR-einstieg-010) und Querformat-Erkennung (TR-oberflaeche-011) ergänzen.

## Vor dem Gate-Check (Stand bei dieser Review)

| Punkt | Stand |
|---|---|
| `tests/unit/`, `tests/integration/` | vorhanden, aber nicht eingecheckt (Arbeit der Test-Setup-Session läuft) |
| `.github/workflows/tests.yml` | vorhanden, nicht eingecheckt (dieselbe Session) |
| `design/accessibility-requirements.md` | fehlt (UX-Session läuft) |
| `design/ux/interaction-patterns.md` | fehlt (UX-Session läuft) |

`/gate-check pre-production` erst, wenn diese vier eingecheckt sind und die ADRs Accepted sind.

Erneut ausführen: `/architecture-review` nach jeder ADR-Ergänzung oben und nach Prüfpunkt A.

---

## Anhang: Rückverfolgungsmatrix (241 IDs)

Status: 🟡 gedeckt durch Proposed-ADR · 🟡 Vertrag = vom Modulvertrag/Datenformat aufgenommen · ⚠️ teilweise · ❌ geplant = spätere ADR vorgesehen · ❌ keine ADR. Anforderungstexte gekürzt, Zeilenverweise entfernt; maßgeblich ist die Baseline.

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
| TR-brennpunkte-009 | BM | Die Oberfläche übernimmt eine neue Liste nur beim Öffnen, beim Schließen eines Sheets und nach jeder angenomme… | ADR-0007 §1, §2; ADR-0005 §7 — Übernahmezeitpunkte Darstellungszustand; ≤ 100 ms mit bis zu 9 `kommando_pruefen` ohne Budget. | ⚠️ |
| TR-brennpunkte-010 | BM | Alle Stellschrauben sind Klasse B und stehen in der Klasse-B-Datei; eine Änderung erhöht die Regeldaten-Versio… | ADR-0004 | 🟡 |
| TR-einstieg-001 | EI L32, AC-1 L293 | Der Ladebildschirm steht bis zum Ladeergebnis von Spielstand: statisch, ohne Bewegung, ohne Bedienelement. Ein… | ADR-0002 Constraints L70; ADR-0005 L465 — Statischer Ladebildschirm ist UI; Ladezeit-Budget `project.yaml` nur genannt, auf keine Schicht verteilt, ungemessen. | ⚠️ |
| TR-einstieg-002 | EI L35–46, AC-2 L294 | Die Verteilung auf genau einen Bildschirm folgt dem Ladeergebnis L1 bis L10 und dem Kontext Tab oder App. | ADR-0002 Key Interfaces L232 (`geladen(LadeErgebnis)`); ADR-0007 §2 — Signal existiert, aber Werte L1–L10 und Weg des Ladeergebnisses zum Einstieg sind nicht festgelegt. | ⚠️ |
| TR-einstieg-003 | EI L39, L50, AC-3 L295, OQ-1 L339 | Der Host erkennt Tab gegenüber Home-Screen-App und iOS gegenüber anderen Systemen für den Text der Anleitung. … | Web-Plattform-Bündel (architecture.md L210; ADR-0007 §8 L140) — iOS-Erkennung ausdrücklich dorthin verschoben; `display-mode` nur im Spielstand-Adapter (ADR-0002 §1, TR-spielstand-014). | ❌ geplant |
| TR-einstieg-004 | EI L50; Spike 3 L72–75 | Installation: Die Anleitung hat keinen Install-Knopf, weil iOS keine Aufforderung bietet. Ein Web-Manifest mit… | ADR-0003 (benannt, entschieden in späterer ADR) | ❌ geplant |
| TR-einstieg-005 | EI L46, L138 | Fehlt IndexedDB: Zustand „Ohne Speicher“, Dialog und Hinweisband, kein Gründungsblatt. | — (ADR-0002 §1/§2 nur `IdbAdapter`) — Fehlende IndexedDB (privates Fenster) als Ladeergebnis/Zustand nirgends behandelt, nicht in „Später“; Ergänzung ADR-0002 nötig. | ❌ |
| TR-einstieg-006 | EI L95, AC-12 L313 | Der Abschnitt `einstieg` liegt außerhalb der Prüfsumme des Simulationszustands und in der Datenprüfsumme. Er r… | ADR-0002 §7 + Tabelle L338 (TR-spielstand-004) — Reservierter Abschnitt und Prüfsummen-Einordnung gedeckt; Schreibweg aus Darstellung und Übernahme in neue Welt fehlen. | ⚠️ |
| TR-einstieg-007 | EI L58, AC-11 L309, AC-22 L329 | Einstieg sendet keine Kommandos und liest nur Lesesichten. Ein Lauf mit Einstieg und einer ohne ergeben diesel… | ADR-0007 §2 L89; ADR-0005 §7 L181/L197; ADR-0008 §4 Scans | 🟡 |
| TR-einstieg-008 | EI L58, AC-5 L300; EO L129–131 | Solange ein Schritt steht, wirken nur die Knöpfe der Textkarte. Karte, Leiste und Sheets nehmen nichts an, der… | ADR-0007 | 🟡 |
| TR-einstieg-009 | EI L80–82, AC-9 L307 | Teil 2 startet nach einer Bedingung über 17, 16, Nachweis, Kern Live und Brennpunkte, geprüft zu vier Ereignis… | ADR-0007 §1/§2 (`kern_status`); ADR-0004 §4 L127 — Bedingung über Lesesichten ist UI; Zugriff der Darstellung auf den `Regeldaten`-Leser des Nachweises ist nicht vorgesehen. | ⚠️ |
| TR-einstieg-010 | EI L260 | Der Text skaliert mit der Systemschrift bis 200 %. Die Textkarte wächst nach oben, die Knöpfe bleiben unter `d… | — — Systemschrift-Skalierung bis 200 % braucht Plattform-API im Web-Build; weder ADR noch Web-Plattform-Bündel nennen sie. | ❌ |
| TR-engpass-001 | engpass | Kaikapazität je ohne eigene `quelle`; Kern Regel 16 nennt diese Ausnahme inzwischen selbst. Zustand hält `kais… | ADR-0005 §6 (Z.164), §2; Folge-Tabelle Z.509 | 🟡 |
| TR-engpass-002 | engpass | Synchrone API: `kai_anfragen`, `kai_freigeben`, `kai_verlassen`; Rückruf `kai_zugewiesen` an Schiffe im selben… | ADR-0005 | 🟡 |
| TR-engpass-003 | engpass | Warteschlange speichert keine Reihenfolge; Ordnung wird bei jeder Zuweisung aus Grundsatz + Alterssicherung + … | ADR-0005 §2; ADR-0001 Constraints Z.82 | 🟡 Vertrag |
| TR-engpass-004 | engpass | `lade_regeln` liefert Wahl Beim Laden, Höchstmenge, `umstieg_grenze_teu`; Bremse prüft bei jedem Aufruf die ak… | ADR-0005 §8, Matrix Z.216 | 🟡 |
| TR-engpass-005 | engpass | Keine Ereignisse, keine Zufallsziehungen, `rund_div`, kein Fließkomma; einzige `ab_div`-Ausnahme `kais_noetig`… | ADR-0005 | 🟡 |
| TR-engpass-006 | engpass | Zustandsschlüssel `engpass` Version 1: abweichende `kais`, `belegt`, Warteschlangen mit `anfrage_t`, `stau_sei… | ADR-0005, ADR-0002 | 🟡 |
| TR-engpass-007 | engpass | Kommandos `grundsatz_setzen` und `kais_setzen`, Ablehnungsgründe in Reihenfolge. | ADR-0005 §4, Z.122 und Z.127 | 🟡 |
| TR-engpass-008 | engpass | Engpass ist gelesen, nicht gespeichert; Lesesicht je und je Besitzer höchstens `engpass_max` 3 nach Schwere pl… | ADR-0005 §3 (Z.112), §7 Lesewege; ADR-0007 §1 | 🟡 |
| TR-engpass-009 | engpass | Steigt `start_kais` durch neue Regeldaten, weist Engpass beim Laden nach Regel 4 zu: nach der Übernahme des Sp… | ADR-0004, ADR-0002, ADR-0005 | 🟡 |
| TR-engpass-010 | engpass | Tippantwort ≤ 100 ms, Wahl ändert nur Anzeige. | ADR-0007 §1; ADR-0003 §5 (Z.118) — Snapshot-Lesen und kein Leerlauf-Deckel tragen es; 100-ms-Budget und Messweg nennt keine ADR. | ⚠️ |
| TR-ereignisse-001 | EV | Ein Stammobjekt „Weltplan“ nach den Häfen; seine `quelle` ist Quelle aller Ereignisse und Ziehungen des System… | ADR-0005 | 🟡 |
| TR-ereignisse-002 | EV | Drei Ereignisarten `ereignis_planen`, `ereignis_beginn`, `ereignis_ende`, Phasen aus der Regeldatei; Ereigniss… | ADR-0005 | 🟡 |
| TR-ereignisse-003 | EV | Fünf Ziehungen je Planung über `zufall_wert`/`zufall_bereich` mit Index `8·k + i`, streng steigend je Quelle u… | ADR-0005 | 🟡 |
| TR-ereignisse-004 | EV | Unabhängig von Spieler- und KI-Kommandos: Kontrollverläufe sehen dieselben Ereignisse; einzige Ausnahme ist ei… | ADR-0005 §5 (Z.152); ADR-0006 Guidelines Z.158 — Welt-Seed-Ziehung trägt Unabhängigkeit; Ausnahme „Verschiebung durch `ereignisse_je_sekunde_max`“ ungeregelt (wie schiffe-006). | ⚠️ |
| TR-ereignisse-005 | EV | `vorlauf_s` > `horizont_s` als Querprüfung von Klasse A gegen Klasse B: Verletzt `vorlauf_s` sie schon gegen d… | ADR-0004 | 🟡 |
| TR-ereignisse-006 | EV | Beginn ruft `nachfrage_faktor` bei Fracht und Nachfrage; Ablehnung → sofort Beendet, eigener Fehlerzähler +1. | ADR-0005 | 🟡 |
| TR-ereignisse-007 | EV | Zustand `ereignisse` v1, in der Prüfsumme; Aufräumen nur in `ereignis_planen`. | ADR-0005 §2, §13 (Z.269) | 🟡 |
| TR-ereignisse-008 | EV | Lesesicht auch im Fork; die KI liest sie nicht. | ADR-0005 §7 (Z.192); ADR-0001 E4 | 🟡 |
| TR-ereignisse-009 | EV | Alle drei Ereignisarten im Ereignisstrom für Zeitraffer und Logbuch. | ADR-0007 §3 (Z.94); ADR-0001 E1 — Strom-Mechanik da; Auswahl der Arten und Bedeutung der 6 Werte je Eintrag fehlen. | ⚠️ |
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
| TR-fracht-011 | fracht | Tipp auf Hafen/Linie → Panel ≤ 100 ms bis zum ersten Frame, gemessen auf dem iPhone 18 Pro. | ADR-0007 §1; ADR-0003 §5 — Wie engpass-010: Architekturbasis da, 100-ms-Panelbudget und Messung am iPhone ohne ADR. | ⚠️ |
| TR-fracht-012 | fracht | Fork der Prognose/Nachweis muss `fracht` vollständig mitführen; Speichern/Laden in frischer Instanz liefert id… | ADR-0002, ADR-0008 | 🟡 |
| TR-identitaet-001 | RI L49–50; SK Regel 26 L83 | Bei der Anlage einer Welt entsteht als Erstes der Abschnitt `identitaet`, noch vor dem Startzustand von Invest… | ADR-0005 §1 L92 (Systemordnung `identitaet` zuerst), §2 | 🟡 |
| TR-identitaet-002 | RI L51, AC-9 L242 | Die Lesesicht `identitaet_lesen` liefert `name`, `hausfarbe_schluessel`, `hausfarbe_hex`, `heimathafen`, `heim… | ADR-0005 §3; §7 L192 | 🟡 |
| TR-identitaet-003 | RI L39, L151, AC-10 L243 | Die Hausfarbe wird als Schlüssel gespeichert. Den Hex-Wert liefern die Darstellungsdaten. Ist der Schlüssel un… | ADR-0005 §2; ADR-0004 §1 L88, §4 L131 — Schlüssel im Zustand passt; Ort der Hex-Palette in Darstellungsdaten (ADR-0004 nennt nur `weltkarte.json`) offen. | ⚠️ |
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
| TR-investitionen-008 | IN | `kauf_vorpruefen` als eigene Vorprüfung außerhalb der Kommandoprüfung, damit geloggte Käufe im Kontrollverlauf… | ADR-0008 §6 (Z.157); ADR-0005 §3, §7, §8 — `kauf_vorpruefen` nur als Seam erwähnt; Aufrufweg für EO und KI nicht festgelegt (W5). | ⚠️ |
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
| TR-ki-007 | KI | Zustand `ki` v1 nur `grundsatz_seit` je Besitzer, in der Prüfsumme; fehlender Schlüssel → Migration auf Startz… | ADR-0005 §2; ADR-0002 §8, §9 Schritt 5 — Migration Version für Version geregelt; fehlender Abschnitt in altem Spielstand nicht (W6). | ⚠️ |
| TR-ki-008 | KI | Pro Zug Lesezugriff auf Lesesichten von Liniennetz, Schiffe, Fracht, Engpass, Wirtschaft, Investitionen und `i… | ADR-0008, ADR-0005 | 🟡 |
| TR-ki-009 | KI | Budget `ki_zug_us`: Planwert ≤ 380 µs auf dem Referenzgerät, Summe 72 960 µs für 8 Tage Nachholen; ein p99 zwi… | ADR-0008, ADR-0005 | 🟡 |
| TR-ki-010 | KI | Regeldaten Klasse A, nur `ki_zug_us` und `ki_name` Klasse B; Ladeprüfung Heimathafen/Ersatzhafen. Eigener Absc… | ADR-0004 | 🟡 |
| TR-ki-011 | KI | `linie_kaufen` und `region_erschliessen` der KI erscheinen im Ereignisstrom für das Logbuch. | ADR-0007 §3 — Ob Kommandos (Phase 255) im Ereignisstrom erscheinen, legt keine ADR fest. | ⚠️ |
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
| TR-liniennetz-012 | liniennetz | Tippantwort ≤ 100 ms vom Bedienelement, ohne auf den Kern zu warten. | ADR-0007 §1; ADR-0003 §5 — „Ohne auf den Kern zu warten“ getragen durch Snapshot; 100-ms-Budget ungeregelt. | ⚠️ |
| TR-messung-001 | TM L28, AC-1 L343, AC-2 L344 | Die Messung läuft nur auf der Host-Seite. Sie schreibt nie in Simulationszustand, Log oder Journal und vergibt… | ADR-0005, ADR-0008, ADR-0007 | 🟡 |
| TR-messung-002 | TM L28, L242–244, AC-22 L371 | Host-Eingänge: Wanduhr UTC, Zeitzonen-Offset und Build-Kennung. Der Kern sieht keine Wanduhr. | ADR-0003 | 🟡 |
| TR-messung-003 | TM L33–47, AC-4 L346, AC-26 L373, AC-27 L375 | Ein Besuchssatz entsteht bei einem von drei Auslösern. Er wird vor dem Sicherungspunkt am Ende des Nachholens … | ADR-0002 §6; ADR-0003 §6; ADR-0007 §4 — Sicherungspunkte gedeckt; wie `messung` vor dem Sicherungspunkt am Nachhol-Ende in den Platz kommt, offen. | ⚠️ |
| TR-messung-004 | TM L65, `messung_groesse` L160–175, AC-9 L351, AC-13 L355 | Der Abschnitt `messung` hat höchstens 14 072 B binär. Er liegt außerhalb der Prüfsumme des Simulationszustands… | ADR-0002 §7 + L338 (TR-spielstand-004); §13 `LWEX` — Reservierter Abschnitt reist mit Export; Obergrenze 14 072 B, Schreibweg und Übernahme bei neuer Welt fehlen. | ⚠️ |
| TR-messung-005 | TM L29 | Die Schalter sind Klasse-B-Daten außerhalb der Regeldaten-Version. Ein Umschalten ändert weder Version noch Zw… | ADR-0004 §1 L86–87 | 🟡 |
| TR-messung-006 | TM L52–61, L89–93 | Lesezugriffe: die Nachweis-Lesesicht bei Bereit, die Prognose-Ablage, Investitionen und Käufe nach `t_i` für S… | ADR-0007 | 🟡 |
| TR-messung-007 | TM L72, L181–195, L304–318, AC-24 L380 | „Messung teilen“ erzeugt kompaktes JSON `LWME` v1, mit „Als Text kopieren“ und „Datei teilen“. Große Ganzzahle… | ADR-0002 §13 (`download_buffer` aus Tipp); ADR-0004 §2 — Datei-Download-Muster vorhanden; Zwischenablage, Teilen-API und int64-sichere `LWME`-Kodierung nicht entschieden. | ⚠️ |
| TR-messung-008 | TM AC-25 L384 | Budget auf dem Referenzgerät: Teilen ≤ 100 ms, Übernahme eines Fensters mit 3 Eingriffen ≤ 1 ms. | ADR-0008 §7/§8 (Sonden, Messung in der Story) — Messwerkzeug vorhanden; Budget 100 ms/1 ms in keiner ADR, Teilen im Hauptthread ohne Scheibenplanung. | ⚠️ |
| TR-messung-009 | TM L66, OQ-7 L399 | Der Export-Build muss eine Versionskennung setzen, die das Spiel zur Laufzeit lesen kann. | ADR-0003 L273 → ADR-0008 L138 — Build-Kennung als Host-Eingang benannt; wie der Export sie setzt, regelt keine ADR, „Build und Auslieferung“ nennt sie nicht. | ⚠️ |
| TR-messung-010 | TM L71, AC-23 L379 | Das Spiel zeigt aus der Messung nichts an: keinen Tageszähler, keine Quote, kein Prozent, keine Serie. Ein Sch… | ADR-0007 §4; ADR-0008 §4 Scans | 🟡 Vertrag |
| TR-messung-011 | TM L210 | Versionierung: Ist die Version von `messung` höher als die des Builds, heißt es „Bitte aktualisieren“. Ist sie… | ADR-0002 §8 — Migrationskette n→n+1 gedeckt; Fall „Abschnittsversion höher als Build“ („Bitte aktualisieren“) nirgends geregelt. | ⚠️ |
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
| TR-nachweis-015 | NW | Beim Fertigstellen liest der Nachweis die Prognose-Ablage der Eingriffs-ID und rechnet `sp` neu aus `delta` un… | ADR-0006 §2; ADR-0005 §7 (Z.195) — Prognose-Ablage existiert, aber Leseweg Nachweis → Ablage fehlt in der Lesewege-Tabelle (W4). | ⚠️ |
| TR-nachweis-016 | NW | Verdrängung: Es gibt höchstens `zwischenstand_max` Zwischenstände. Legt ein Eingriff einen dritten an, verdrän… | ADR-0006 §3 Verdrängung (Z.122); ADR-0001 E3 (Z.157–161) | 🟡 |
| TR-nachweis-017 | NW | Der Kern bietet die Lesesicht `verdraengt_bei_naechstem_eingriff` mit dem betroffenen Fenster; die Entscheidun… | ADR-0001 E3 (Z.161); ADR-0006 §3 (Z.122) | 🟡 |
| TR-oberflaeche-001 | EO L19, L145, L353; SK L464 | 17 liest keinen Kernzustand direkt, nur Lesesichten über `LesesichtPort`, dazu den Kern-Status mit Zustand und… | ADR-0005, ADR-0007 | 🟡 |
| TR-oberflaeche-002 | EO L75, AC-14 L536 | Jedes Maßnahmen-Feld wird beim Öffnen und bei jedem neuen Snapshot mit `KommandoPort.kommando_pruefen` geprüft… | ADR-0007, ADR-0005 | 🟡 |
| TR-oberflaeche-003 | EO L77–81, AC-16 L538, OQ-10 L595 | 17 sendet über `KommandoPort.kommando_senden`; dort vergibt der Kern bei der Annahmeprüfung die Eingriffs-ID. … | ADR-0007 | 🟡 |
| TR-oberflaeche-004 | EO L82, AC-17 L539 | 17 liest Zustand und Grund des Kerns über `LesesichtPort.kern_status`, nicht über den Spielstand. Ist der Kern… | ADR-0007 | 🟡 |
| TR-oberflaeche-005 | EO L87–88, AC-19 L541 | Prognose-Steuerung: 17 liefert Kandidaten und meldet Öffnen, Schließen, Wahl und „Katalog neu lesen“. Ein Lauf… | ADR-0006 §2; ADR-0001 Entscheidung 4 — Lauf/Forks gedeckt; Steuerweg EO→Prognose und Verwerfen beim Schließen/Überdecken fehlen (nur Pausiert/Nachholen L97). | ⚠️ |
| TR-oberflaeche-006 | EO L44, L108, AC-11 L533, AC-24 L546 | Der Sheet-Stapel hat höchstens 2 Ebenen und rückt nach. Bei jedem Öffnen, Wechsel, Höhenwechsel und Schließen … | ADR-0007 §1 L81 (offene Sheets als Darstellungszustand) | 🟡 Vertrag |
| TR-oberflaeche-007 | EO OQ-1 L586, AC-1 L520 | Der Web-Export muss die Safe-Area-Maße von iOS Safari und der Home-Screen-App liefern. Ohne sie stimmen `leist… | ADR-0007 (benannt, entschieden in späterer ADR) | ❌ geplant |
| TR-oberflaeche-008 | EO L322, AC-30 L555, OQ-2 L587 | Die Systemgeste Zurück wird abgefangen: in Ebene 2 wie „‹ Zurück“, in Ebene 1 wie Schließen, in Ruhe ohne Wirk… | ADR-0007 (benannt, entschieden in späterer ADR) | ❌ geplant |
| TR-oberflaeche-009 | EO L83, AC-18 L540 | Keine Bildschirmtastatur außer bei „Import als Text“. Beträge gehen über Stufen-Chips, Häfen über die Karte. | ADR-0007 (benannt, entschieden in späterer ADR) | ❌ geplant |
| TR-oberflaeche-010 | EO L434–435, AC-40 L574 | Eine Wahl ist im nächsten Bild sichtbar. Ein Sheet beginnt ≤ 33 ms nach dem Kartentreffer und fährt in 200 ms … | ADR-0007 | 🟡 |
| TR-oberflaeche-011 | EO L114, AC-26 L548 | Im Querformat liegt ein Vollbild-Hinweis über allem, und es gibt keine Eingabe. Sheets und Wahl bleiben erhalt… | ADR-0007 §7 `EingabeSperre` L135 — Eingabesperre im Querformat gedeckt; Erkennung der Ausrichtung im Web nicht entschieden, nicht im Web-Plattform-Bündel. | ⚠️ |
| TR-oberflaeche-012 | EO L472, L594 (OQ-9) | Alle Texte laufen über Sprachschlüssel der besitzenden Systeme, die eigenen mit Präfix `eo_`. Ob der getrennte… | ADR-0007 | 🟡 |
| TR-prognose-001 | PG | Ein Lauf legt vom selben Stand einen Basis-Fork und je Kandidat einen Kandidaten-Fork an; das Kandidatenkomman… | ADR-0006 §2 (Z.95); ADR-0005 §7 (Z.177) | 🟡 |
| TR-prognose-002 | PG | Fork mit Ersatz-Seed: `prognose_seed` aus `zufall_wert` als reine Funktion, ohne Änderung von Zufallsindex ode… | ADR-0005 §5 (Z.155); ADR-0001 E4; ADR-0006 Z.158 | 🟡 |
| TR-prognose-003 | PG | Forks rechnen reihum Messpunkt für Messpunkt; kein Fork erreicht Messpunkt j+1, solange ein anderer j nicht er… | ADR-0006 §2 (Z.95) | 🟡 |
| TR-prognose-004 | PG | Messwert ist das Betriebsergebnis aus der Lesesicht von Wirtschaft im Fork, gelesen nach allen Ereignissen der… | ADR-0005 §7 (Z.194) | 🟡 |
| TR-prognose-005 | PG | Höchstens ein sichtbarer Lauf; Verwerfen beim Wechsel oder Schließen der Oberfläche, bei Pausiert und beim Rüc… | ADR-0006 §2 (Z.97); ADR-0001 E3 (Z.165) — Pausiert und Rückfall geregelt; Schließen der Oberfläche und Rückkehr nach „Wartet“ mit Kandidaten fehlen (W2). | ⚠️ |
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
| TR-schiffe-006 | schiffe | Burst-Grenze des Kerns 7000 Ereignisse je Spielsekunde; Überschuss nach t+1, E steigt. Ein Schiff erzeugt ≤ 2 … | ADR-0008 §5 (Z.142), §6 (Z.153); ADR-0001 E1 — `ereignisse_je_sekunde_max` nur als Seam/Pflichtwert; Verschiebung des Überschusses nach t+1 regelt keine ADR. | ⚠️ |
| TR-schiffe-007 | schiffe | Gerätebudget iPhone 18 Pro/Safari: 7000 Ereignisse in ≤ 1000 ms Wanduhr, Kern bleibt Live, Rückstand < `live_r… | ADR-0008 | 🟡 |
| TR-schiffe-008 | schiffe | Render-Budget: 150 eigene fahrende Rümpfe mit Heckwelle ≥ 3564 Bilder/60 s, ≤ 36 Intervalle ≥ 33 ms, +≤ 1 Draw… | ADR-0003 §4/§5; ADR-0007 §5 — Bildbudget-Rahmen da; Zeichentechnik für 150 Rümpfe (≤ 1 Draw-Call) fehlt; Widerspruch W1. | ⚠️ |
| TR-schiffe-009 | schiffe | `flotte_max` 150 je Besitzer ist aus Ereignisbudget abgeleitet. | ADR-0005 | 🟡 |
| TR-schiffe-010 | schiffe | Lesesicht je Schiff, je Linie, je Besitzer, `zuteilung_vorschau` ohne Zustandsänderung. | ADR-0005 | 🟡 |
| TR-schiffe-011 | schiffe | Neue Regeldaten wirken erst ab nächster Reise/Liegezeit; geplante Ereignisse bleiben; `kapazitaet` kann unter … | ADR-0002 §9 Schritt 7 (Z.159); ADR-0004 §9 | 🟡 |
| TR-schiffe-012 | schiffe | Tippantwort ≤ 100 ms ohne Kommando; Karte ändert sich erst nach Journal-Bestätigung. | ADR-0007 §2 (Z.87); ADR-0002 §3 — Journal-Bestätigung vor Wirkung geregelt; 100-ms-Tippantwort ohne Budget/Messweg. | ⚠️ |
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
| TR-wirtschaft-009 | wirtschaft | Lesesicht je Konto für UI, Prognose, Nachweis. Stichtage erscheinen im Ereignisstrom. | ADR-0005 §3, §7; ADR-0007 §3 — Lesesicht und Leser geregelt; welche Arten der Ereignisstrom führt (Stichtage), legt keine ADR fest. | ⚠️ |
| TR-wirtschaft-010 | wirtschaft | Tippantwort ≤ 100 ms. | ADR-0007 §1; ADR-0003 §5 — Wie engpass-010. | ⚠️ |
| TR-zeitraffer-001 | ZR L32, L92, AC-1 L407, AC-2 L408 | Ein Lauf beginnt nur auf das Kern-Signal „Öffnen“, das 16 über `LesesichtPort.kern_status` liest. Bei einer ne… | ADR-0007 §3 L97; Key Interfaces L163 (`oeffnen_seit`) | 🟡 |
| TR-zeitraffer-002 | ZR L20, L37–38, L40, L92, L269, F2 L127–140, AC-6 L412; SK Regel 24 L81, AC-80 L648 | 16 meldet sich über `EreignisstromPort.abonnieren` als Abnehmer an, meldet `t_lauf` je Bild mit `t_lauf_melden… | ADR-0007 | 🟡 |
| TR-zeitraffer-003 | ZR F1 L111–123, F6 L195–203, AC-3 L409 | Die Laufdauer `lauf_ms` liegt bei 2000 bis 5000 ms Wanduhr. `zeitraffer_us` = `lauf_ms`·1000 geht an den Kern,… | ADR-0007 §3, Key Interfaces L166–170 — Ereignisstrom gedeckt; Übergabe `zeitraffer_us` an den Kern fehlt in der Port-Signatur. | ⚠️ |
| TR-zeitraffer-004 | ZR F2 L139 | Das Produkt `abw_s · e_ms` braucht 64-Bit-Ganzzahl. Alle Formeln nutzen ganzzahlig `rund_div` und `ab_div`. | ADR-0001 L82; ADR-0005 L71; ADR-0008 §4 — Ganzzahl-Pflicht und Fließkomma-Scan gelten nur für den Kern; Darstellung und gemeinsame `rund_div`/`ab_div` ungeregelt. | ⚠️ |
| TR-zeitraffer-005 | ZR L39, F5 L180–189, AC-7 L413 | Fehlt die Scheibe, hält der Läufer, und nach 600 ms erscheint „Netz holt auf …“. Ab etwa 2,6 Tagen Abwesenheit… | ADR-0007 §3 (Pull mit Gegendruck); ADR-0005 §7 L189 („Netz holt auf“) | 🟡 |
| TR-zeitraffer-006 | ZR L41, AC-12 L421 | Ein Tipp beendet den Lauf sofort: Abmelden mit `EreignisstromPort.abmelden`, Puffer leer, Grenze `t_lauf` entf… | ADR-0007 | 🟡 |
| TR-zeitraffer-007 | ZR L64–70, F7 L209–224, AC-11 L417, AC-38 L459 | Der Spielstand-Abschnitt `logbuch` hält höchstens 128 Zeilen zu 16 B plus 32 B plus ein Kennzeichen „verworfen… | ADR-0002 §7 + L338 (TR-spielstand-004) — `logbuch` als reservierter Abschnitt eingeordnet; Größe, Schreibweg aus Darstellung und Headless-Fehlen nicht festgelegt. | ⚠️ |
| TR-zeitraffer-008 | ZR L64, AC-13 L422 | Die Logbuch-Zeilen kommen aus den Kern-Zusammenfassungen, unabhängig vom Puffer. Zuschauen und Überspringen er… | ADR-0005 §7 L191 („Zusammenfassungen“); ADR-0007 §3 — Zusammenfassungen nur benannt; keine Port-Methode in ADR-0007 Key Interfaces, Byte-Gleichheit nicht abgesichert. | ⚠️ |
| TR-zeitraffer-009 | ZR AC-35 L456, OQ-8 L474 | Kein Bild des Laufs dauert länger als 33 ms. Das Kriterium ist vorläufig bis zum Zeitraffer-Spike; `wand_pct` … | ADR-0007 | 🟡 |
| TR-zeitraffer-010 | ZR L245–246, AC-22 L434, AC-28 L446 | Sichtbarkeit: Ist der Tab im Lauf kürzer als `besuch_pause_s` versteckt, ruhen Lauf-Uhr und Rechnen. Ist er lä… | ADR-0003 | 🟡 |
| TR-zeitraffer-011 | ZR L375, OQ-5 L471, AC-15 L424 | Reduzierte Bewegung kommt aus der Systemeinstellung oder einer Spiel-Option. Dann gibt es keinen Lauf und kein… | Web-Plattform-Bündel (`prefers-reduced-motion`, L210; ADR-0007 §8 L140) — Quelle der Einstellung ausdrücklich verschoben; Abmelden bei reduzierter Bewegung in ADR-0007 §3 L95. | ❌ geplant |
| TR-zeitraffer-012 | ZR L372–374, AC-34 L455 | Zugänglichkeit: Der Lauf-Satz wird genau einmal über eine Live-Region angesagt. Leertaste und Escape beenden d… | ADR-0007 | 🟡 |
