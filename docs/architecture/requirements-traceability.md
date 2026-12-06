# Architecture Traceability Index
Last Updated: 2026-12-06
Engine: Godot 4.7.2
Quelle: `docs/architecture/architecture-review-2026-12-06.md` (Verdikt CONCERNS), Stand cfb3d9f

## Coverage Summary
- Total requirements: 241 IDs, davon 240 aktiv (TR-investitionen-007 entfallen)
- Covered: 0 durch Accepted-ADRs; 186 (78 %) durch Proposed-ADRs (170 gedeckt, 16 über Modulvertrag/Datenformat)
- Partial: 40
- Gaps: 14 (12 mit geplanter späterer ADR, 2 ohne)

Alle ADRs (ADR-0001 bis ADR-0008) sind Proposed. Stories, die sich auf sie beziehen, bleiben bis Accepted blockiert.

## Full Matrix

Status: 🟡 gedeckt durch Proposed-ADR · 🟡 Vertrag = vom Modulvertrag (ADR-0005) bzw. Datenformat (ADR-0004) aufgenommen · ⚠️ teilweise · ❌ geplant = spätere ADR vorgesehen · ❌ keine ADR. Anforderungen gekürzt; der volle Wortlaut steht in `tr-registry.yaml`.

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

## Known Gaps

| TR-ID | System | Anforderung | ADR | Status |
|---|---|---|---|---|
| TR-einstieg-003 | EI L39, L50, AC-3 L295, OQ-1 L339 | Der Host erkennt Tab gegenüber Home-Screen-App und iOS gegenüber anderen Systemen für den Text der Anleitung. … | Web-Plattform-Bündel (architecture.md L210; ADR-0007 §8 L140) — iOS-Erkennung ausdrücklich dorthin verschoben; `display-mode` nur im Spielstand-Adapter (ADR-0002 §1, TR-spielstand-014). | ❌ geplant |
| TR-einstieg-004 | EI L50; Spike 3 L72–75 | Installation: Die Anleitung hat keinen Install-Knopf, weil iOS keine Aufforderung bietet. Ein Web-Manifest mit… | ADR-0003 (benannt, entschieden in späterer ADR) | ❌ geplant |
| TR-einstieg-005 | EI L46, L138 | Fehlt IndexedDB: Zustand „Ohne Speicher“, Dialog und Hinweisband, kein Gründungsblatt. | — (ADR-0002 §1/§2 nur `IdbAdapter`) — Fehlende IndexedDB (privates Fenster) als Ladeergebnis/Zustand nirgends behandelt, nicht in „Später“; Ergänzung ADR-0002 nötig. | ❌ |
| TR-einstieg-010 | EI L260 | Der Text skaliert mit der Systemschrift bis 200 %. Die Textkarte wächst nach oben, die Knöpfe bleiben unter `d… | — — Systemschrift-Skalierung bis 200 % braucht Plattform-API im Web-Build; weder ADR noch Web-Plattform-Bündel nennen sie. | ❌ |
| TR-identitaet-005 | RI L78, AC-17 L258, OQ-1 L268 | Texteingabe im Godot-Web-Build auf iPhone und Android: Tastatur, Umlaute und das automatische `’` von iOS. Das… | ADR-0007 (benannt, entschieden in späterer ADR) | ❌ geplant |
| TR-identitaet-006 | RI L90–98, L108, L122 | Die Namensformeln brauchen Unicode-Kategorien, NFC-Normalisierung und Casefolding. Ob GDScript oder die Engine… | „Text und Lokalisierung“ (architecture.md L212) — NFC und Casefolding ausdrücklich dort vorgesehen, in GDScript ungeprüft. | ❌ geplant |
| TR-identitaet-009 | RI L144, L205 | Bei offener Bildschirmtastatur rückt das Blatt darüber, und „Reederei gründen“ bleibt sichtbar. Dafür braucht … | ADR-0007 (benannt, entschieden in späterer ADR) | ❌ geplant |
| TR-karte-005 | KN L340, L494, AC-35 L575, OQ-4 L595 | Im Web-Export sind Browser-Zoom, Doppeltipp-Zoom, Pull-to-Refresh und Zurück-Wischen technisch gesperrt. Die S… | ADR-0007 (benannt, entschieden in späterer ADR) | ❌ geplant |
| TR-karte-009 | KN L333, AC-21 L552, L140 | Ändern sich Bildmaß, Drehung, Browserleiste oder Safe Area, werden `massstab_ue` und Platzwahl ohne Übergang n… | ADR-0007 (benannt, entschieden in späterer ADR) | ❌ geplant |
| TR-karte-011 | KN L80, L351, AC-24 L558 | Reduzierte Bewegung schaltet die Heckwelle und alle Übergänge ab; es erscheint nur das Schlussbild. Ein Umscha… | Web-Plattform-Bündel (`prefers-reduced-motion`, L210); ADR-0007 §5 — Verhalten ist UI, aber Quelle und Live-Umschaltung der Einstellung sind dorthin verschoben. | ❌ geplant |
| TR-oberflaeche-007 | EO OQ-1 L586, AC-1 L520 | Der Web-Export muss die Safe-Area-Maße von iOS Safari und der Home-Screen-App liefern. Ohne sie stimmen `leist… | ADR-0007 (benannt, entschieden in späterer ADR) | ❌ geplant |
| TR-oberflaeche-008 | EO L322, AC-30 L555, OQ-2 L587 | Die Systemgeste Zurück wird abgefangen: in Ebene 2 wie „‹ Zurück“, in Ebene 1 wie Schließen, in Ruhe ohne Wirk… | ADR-0007 (benannt, entschieden in späterer ADR) | ❌ geplant |
| TR-oberflaeche-009 | EO L83, AC-18 L540 | Keine Bildschirmtastatur außer bei „Import als Text“. Beträge gehen über Stufen-Chips, Häfen über die Karte. | ADR-0007 (benannt, entschieden in späterer ADR) | ❌ geplant |
| TR-zeitraffer-011 | ZR L375, OQ-5 L471, AC-15 L424 | Reduzierte Bewegung kommt aus der Systemeinstellung oder einer Spiel-Option. Dann gibt es keinen Lauf und kein… | Web-Plattform-Bündel (`prefers-reduced-motion`, L210; ADR-0007 §8 L140) — Quelle der Einstellung ausdrücklich verschoben; Abmelden bei reduzierter Bewegung in ADR-0007 §3 L95. | ❌ geplant |

Vorschläge je Lücke: Bericht, Abschnitt „Lücken ohne ADR“.

## Partial

| TR-ID | System | Anforderung | ADR | Status |
|---|---|---|---|---|
| TR-brennpunkte-009 | BM | Die Oberfläche übernimmt eine neue Liste nur beim Öffnen, beim Schließen eines Sheets und nach jeder angenomme… | ADR-0007 §1, §2; ADR-0005 §7 — Übernahmezeitpunkte Darstellungszustand; ≤ 100 ms mit bis zu 9 `kommando_pruefen` ohne Budget. | ⚠️ |
| TR-einstieg-001 | EI L32, AC-1 L293 | Der Ladebildschirm steht bis zum Ladeergebnis von Spielstand: statisch, ohne Bewegung, ohne Bedienelement. Ein… | ADR-0002 Constraints L70; ADR-0005 L465 — Statischer Ladebildschirm ist UI; Ladezeit-Budget `project.yaml` nur genannt, auf keine Schicht verteilt, ungemessen. | ⚠️ |
| TR-einstieg-002 | EI L35–46, AC-2 L294 | Die Verteilung auf genau einen Bildschirm folgt dem Ladeergebnis L1 bis L10 und dem Kontext Tab oder App. | ADR-0002 Key Interfaces L232 (`geladen(LadeErgebnis)`); ADR-0007 §2 — Signal existiert, aber Werte L1–L10 und Weg des Ladeergebnisses zum Einstieg sind nicht festgelegt. | ⚠️ |
| TR-einstieg-006 | EI L95, AC-12 L313 | Der Abschnitt `einstieg` liegt außerhalb der Prüfsumme des Simulationszustands und in der Datenprüfsumme. Er r… | ADR-0002 §7 + Tabelle L338 (TR-spielstand-004) — Reservierter Abschnitt und Prüfsummen-Einordnung gedeckt; Schreibweg aus Darstellung und Übernahme in neue Welt fehlen. | ⚠️ |
| TR-einstieg-009 | EI L80–82, AC-9 L307 | Teil 2 startet nach einer Bedingung über 17, 16, Nachweis, Kern Live und Brennpunkte, geprüft zu vier Ereignis… | ADR-0007 §1/§2 (`kern_status`); ADR-0004 §4 L127 — Bedingung über Lesesichten ist UI; Zugriff der Darstellung auf den `Regeldaten`-Leser des Nachweises ist nicht vorgesehen. | ⚠️ |
| TR-engpass-010 | engpass | Tippantwort ≤ 100 ms, Wahl ändert nur Anzeige. | ADR-0007 §1; ADR-0003 §5 (Z.118) — Snapshot-Lesen und kein Leerlauf-Deckel tragen es; 100-ms-Budget und Messweg nennt keine ADR. | ⚠️ |
| TR-ereignisse-004 | EV | Unabhängig von Spieler- und KI-Kommandos: Kontrollverläufe sehen dieselben Ereignisse; einzige Ausnahme ist ei… | ADR-0005 §5 (Z.152); ADR-0006 Guidelines Z.158 — Welt-Seed-Ziehung trägt Unabhängigkeit; Ausnahme „Verschiebung durch `ereignisse_je_sekunde_max`“ ungeregelt (wie schiffe-006). | ⚠️ |
| TR-ereignisse-009 | EV | Alle drei Ereignisarten im Ereignisstrom für Zeitraffer und Logbuch. | ADR-0007 §3 (Z.94); ADR-0001 E1 — Strom-Mechanik da; Auswahl der Arten und Bedeutung der 6 Werte je Eintrag fehlen. | ⚠️ |
| TR-ereignisse-010 | EV | Kosten etwa 3 Kern-Ereignisse und 15 Ziehungen je Spieltag, vernachlässigbar gegen 26 000 Ereignisse je Tag. | ADR-0005 §12 — Kosten plausibel klein, aber Ereignisbudget je System bewusst ungemessen und unverteilt. | ⚠️ |
| TR-fracht-010 | fracht | Ereignisbudget: `fracht_ereignisse_tag` ≤ 12·86400/`T_min_s`+1; Anteil am gemeinsamen Budget 7800/Tag. Messung… | ADR-0005 §12 (Z.265); ADR-0008 §7 — Ereignisbudget je System bewusst offen, nur Messwerkzeug festgelegt; 7 800/Tag nicht aufgeteilt. | ⚠️ |
| TR-fracht-011 | fracht | Tipp auf Hafen/Linie → Panel ≤ 100 ms bis zum ersten Frame, gemessen auf dem iPhone 18 Pro. | ADR-0007 §1; ADR-0003 §5 — Wie engpass-010: Architekturbasis da, 100-ms-Panelbudget und Messung am iPhone ohne ADR. | ⚠️ |
| TR-identitaet-003 | RI L39, L151, AC-10 L243 | Die Hausfarbe wird als Schlüssel gespeichert. Den Hex-Wert liefern die Darstellungsdaten. Ist der Schlüssel un… | ADR-0005 §2; ADR-0004 §1 L88, §4 L131 — Schlüssel im Zustand passt; Ort der Hex-Palette in Darstellungsdaten (ADR-0004 nennt nur `weltkarte.json`) offen. | ⚠️ |
| TR-identitaet-007 | RI L41–45, L140–141, AC-13 L251 | Gründung: Erst die Bestätigung beansprucht eine neue Generation und schreibt den Startzustand in beide Plätze.… | ADR-0002 §6, §9 Schritt 2, Key Interfaces; ADR-0007 §7 `EingabeSperre` — Generation und zwei Plätze gedeckt; Gründungsweg (Startzustand schreiben ohne Laden) fehlt im `SpeicherPort`, ebenso Fehlerzustand. | ⚠️ |
| TR-investitionen-008 | IN | `kauf_vorpruefen` als eigene Vorprüfung außerhalb der Kommandoprüfung, damit geloggte Käufe im Kontrollverlauf… | ADR-0008 §6 (Z.157); ADR-0005 §3, §7, §8 — `kauf_vorpruefen` nur als Seam erwähnt; Aufrufweg für EO und KI nicht festgelegt (W5). | ⚠️ |
| TR-karte-012 | KN L43–62, AC-15 L543 | Feste Ebenenfolge 1 bis 14. Innerhalb einer Ebene ist nach `quelle` sortiert, damit nichts flackert. Die Zeich… | ADR-0007 §5; ADR-0005 §6 (`quelle`); ADR-0008 §6 — Stabile Zeichenordnung nicht festgelegt; Test-Seam „Zeichenliste“ fehlt in der Seam-Tabelle ADR-0008 §6. | ⚠️ |
| TR-ki-007 | KI | Zustand `ki` v1 nur `grundsatz_seit` je Besitzer, in der Prüfsumme; fehlender Schlüssel → Migration auf Startz… | ADR-0005 §2; ADR-0002 §8, §9 Schritt 5 — Migration Version für Version geregelt; fehlender Abschnitt in altem Spielstand nicht (W6). | ⚠️ |
| TR-ki-011 | KI | `linie_kaufen` und `region_erschliessen` der KI erscheinen im Ereignisstrom für das Logbuch. | ADR-0007 §3 — Ob Kommandos (Phase 255) im Ereignisstrom erscheinen, legt keine ADR fest. | ⚠️ |
| TR-liniennetz-012 | liniennetz | Tippantwort ≤ 100 ms vom Bedienelement, ohne auf den Kern zu warten. | ADR-0007 §1; ADR-0003 §5 — „Ohne auf den Kern zu warten“ getragen durch Snapshot; 100-ms-Budget ungeregelt. | ⚠️ |
| TR-messung-003 | TM L33–47, AC-4 L346, AC-26 L373, AC-27 L375 | Ein Besuchssatz entsteht bei einem von drei Auslösern. Er wird vor dem Sicherungspunkt am Ende des Nachholens … | ADR-0002 §6; ADR-0003 §6; ADR-0007 §4 — Sicherungspunkte gedeckt; wie `messung` vor dem Sicherungspunkt am Nachhol-Ende in den Platz kommt, offen. | ⚠️ |
| TR-messung-004 | TM L65, `messung_groesse` L160–175, AC-9 L351, AC-13 L355 | Der Abschnitt `messung` hat höchstens 14 072 B binär. Er liegt außerhalb der Prüfsumme des Simulationszustands… | ADR-0002 §7 + L338 (TR-spielstand-004); §13 `LWEX` — Reservierter Abschnitt reist mit Export; Obergrenze 14 072 B, Schreibweg und Übernahme bei neuer Welt fehlen. | ⚠️ |
| TR-messung-007 | TM L72, L181–195, L304–318, AC-24 L380 | „Messung teilen“ erzeugt kompaktes JSON `LWME` v1, mit „Als Text kopieren“ und „Datei teilen“. Große Ganzzahle… | ADR-0002 §13 (`download_buffer` aus Tipp); ADR-0004 §2 — Datei-Download-Muster vorhanden; Zwischenablage, Teilen-API und int64-sichere `LWME`-Kodierung nicht entschieden. | ⚠️ |
| TR-messung-008 | TM AC-25 L384 | Budget auf dem Referenzgerät: Teilen ≤ 100 ms, Übernahme eines Fensters mit 3 Eingriffen ≤ 1 ms. | ADR-0008 §7/§8 (Sonden, Messung in der Story) — Messwerkzeug vorhanden; Budget 100 ms/1 ms in keiner ADR, Teilen im Hauptthread ohne Scheibenplanung. | ⚠️ |
| TR-messung-009 | TM L66, OQ-7 L399 | Der Export-Build muss eine Versionskennung setzen, die das Spiel zur Laufzeit lesen kann. | ADR-0003 L273 → ADR-0008 L138 — Build-Kennung als Host-Eingang benannt; wie der Export sie setzt, regelt keine ADR, „Build und Auslieferung“ nennt sie nicht. | ⚠️ |
| TR-messung-011 | TM L210 | Versionierung: Ist die Version von `messung` höher als die des Builds, heißt es „Bitte aktualisieren“. Ist sie… | ADR-0002 §8 — Migrationskette n→n+1 gedeckt; Fall „Abschnittsversion höher als Build“ („Bitte aktualisieren“) nirgends geregelt. | ⚠️ |
| TR-nachweis-003 | NW | Fünf Messwerte je Verlauf am Zwischenstand `t_z` und am Fensterende `t_ende` sekundengenau lesbar, nur Besitze… | ADR-0005 §7 (Z.195); ADR-0006 §3, Diagramm Z.150 — Lesewege da; Messung am Zwischenstand `t_z` und Halt auf Sekundengrenze im Kontrollrechner nicht geregelt. | ⚠️ |
| TR-nachweis-004 | NW | Der Hauptwert wird am Fensterende gesichert, auch mitten im Nachholen; ein zweites Öffnen ändert ihn nicht. | ADR-0001 E3 (Z.142); ADR-0006 §3 Fälligkeit — Zielzeit-Festlegung geregelt; Sichern des Hauptwerts mitten im Nachholen (Haken im Hauptverlauf) fehlt. | ⚠️ |
| TR-nachweis-015 | NW | Beim Fertigstellen liest der Nachweis die Prognose-Ablage der Eingriffs-ID und rechnet `sp` neu aus `delta` un… | ADR-0006 §2; ADR-0005 §7 (Z.195) — Prognose-Ablage existiert, aber Leseweg Nachweis → Ablage fehlt in der Lesewege-Tabelle (W4). | ⚠️ |
| TR-oberflaeche-005 | EO L87–88, AC-19 L541 | Prognose-Steuerung: 17 liefert Kandidaten und meldet Öffnen, Schließen, Wahl und „Katalog neu lesen“. Ein Lauf… | ADR-0006 §2; ADR-0001 Entscheidung 4 — Lauf/Forks gedeckt; Steuerweg EO→Prognose und Verwerfen beim Schließen/Überdecken fehlen (nur Pausiert/Nachholen L97). | ⚠️ |
| TR-oberflaeche-011 | EO L114, AC-26 L548 | Im Querformat liegt ein Vollbild-Hinweis über allem, und es gibt keine Eingabe. Sheets und Wahl bleiben erhalt… | ADR-0007 §7 `EingabeSperre` L135 — Eingabesperre im Querformat gedeckt; Erkennung der Ausrichtung im Web nicht entschieden, nicht im Web-Plattform-Bündel. | ⚠️ |
| TR-prognose-005 | PG | Höchstens ein sichtbarer Lauf; Verwerfen beim Wechsel oder Schließen der Oberfläche, bei Pausiert und beim Rüc… | ADR-0006 §2 (Z.97); ADR-0001 E3 (Z.165) — Pausiert und Rückfall geregelt; Schließen der Oberfläche und Rückkehr nach „Wartet“ mit Kandidaten fehlen (W2). | ⚠️ |
| TR-schiffe-006 | schiffe | Burst-Grenze des Kerns 7000 Ereignisse je Spielsekunde; Überschuss nach t+1, E steigt. Ein Schiff erzeugt ≤ 2 … | ADR-0008 §5 (Z.142), §6 (Z.153); ADR-0001 E1 — `ereignisse_je_sekunde_max` nur als Seam/Pflichtwert; Verschiebung des Überschusses nach t+1 regelt keine ADR. | ⚠️ |
| TR-schiffe-008 | schiffe | Render-Budget: 150 eigene fahrende Rümpfe mit Heckwelle ≥ 3564 Bilder/60 s, ≤ 36 Intervalle ≥ 33 ms, +≤ 1 Draw… | ADR-0003 §4/§5; ADR-0007 §5 — Bildbudget-Rahmen da; Zeichentechnik für 150 Rümpfe (≤ 1 Draw-Call) fehlt; Widerspruch W1. | ⚠️ |
| TR-schiffe-012 | schiffe | Tippantwort ≤ 100 ms ohne Kommando; Karte ändert sich erst nach Journal-Bestätigung. | ADR-0007 §2 (Z.87); ADR-0002 §3 — Journal-Bestätigung vor Wirkung geregelt; 100-ms-Tippantwort ohne Budget/Messweg. | ⚠️ |
| TR-wirtschaft-004 | wirtschaft | Stichtag läuft identisch in Live, Nachholen, Fork, Kontrollverlauf; nach 101 Tagen 202 Stichtage je Konto nach… | ADR-0001 E3; ADR-0005 §5 (Z.150) — Gleiches Verhalten in allen Läufen getragen; Nachholen über 48 h (101 Tage) ohne Budget. | ⚠️ |
| TR-wirtschaft-009 | wirtschaft | Lesesicht je Konto für UI, Prognose, Nachweis. Stichtage erscheinen im Ereignisstrom. | ADR-0005 §3, §7; ADR-0007 §3 — Lesesicht und Leser geregelt; welche Arten der Ereignisstrom führt (Stichtage), legt keine ADR fest. | ⚠️ |
| TR-wirtschaft-010 | wirtschaft | Tippantwort ≤ 100 ms. | ADR-0007 §1; ADR-0003 §5 — Wie engpass-010. | ⚠️ |
| TR-zeitraffer-003 | ZR F1 L111–123, F6 L195–203, AC-3 L409 | Die Laufdauer `lauf_ms` liegt bei 2000 bis 5000 ms Wanduhr. `zeitraffer_us` = `lauf_ms`·1000 geht an den Kern,… | ADR-0007 §3, Key Interfaces L166–170 — Ereignisstrom gedeckt; Übergabe `zeitraffer_us` an den Kern fehlt in der Port-Signatur. | ⚠️ |
| TR-zeitraffer-004 | ZR F2 L139 | Das Produkt `abw_s · e_ms` braucht 64-Bit-Ganzzahl. Alle Formeln nutzen ganzzahlig `rund_div` und `ab_div`. | ADR-0001 L82; ADR-0005 L71; ADR-0008 §4 — Ganzzahl-Pflicht und Fließkomma-Scan gelten nur für den Kern; Darstellung und gemeinsame `rund_div`/`ab_div` ungeregelt. | ⚠️ |
| TR-zeitraffer-007 | ZR L64–70, F7 L209–224, AC-11 L417, AC-38 L459 | Der Spielstand-Abschnitt `logbuch` hält höchstens 128 Zeilen zu 16 B plus 32 B plus ein Kennzeichen „verworfen… | ADR-0002 §7 + L338 (TR-spielstand-004) — `logbuch` als reservierter Abschnitt eingeordnet; Größe, Schreibweg aus Darstellung und Headless-Fehlen nicht festgelegt. | ⚠️ |
| TR-zeitraffer-008 | ZR L64, AC-13 L422 | Die Logbuch-Zeilen kommen aus den Kern-Zusammenfassungen, unabhängig vom Puffer. Zuschauen und Überspringen er… | ADR-0005 §7 L191 („Zusammenfassungen“); ADR-0007 §3 — Zusammenfassungen nur benannt; keine Port-Methode in ADR-0007 Key Interfaces, Byte-Gleichheit nicht abgesichert. | ⚠️ |

## Superseded Requirements

- TR-investitionen-007: entfallen seit dff2672 (Tag-Listen gibt es im MVP nicht). In der Registry `status: deprecated`.
- TR-fracht-001, TR-schiffe-001, TR-liniennetz-001: nur ihr Tag-Teil ist überholt (ADR-0005 Abschnitt 10); der Rest gilt.
