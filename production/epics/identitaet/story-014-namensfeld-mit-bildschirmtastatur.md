# Story 014: Namensfeld mit Bildschirmtastatur und Blatt über der Tastatur

> **Epic**: Reederei-Identität
> **Status**: Complete
> **Layer**: Presentation
> **Type**: UI
> **Estimate**: M (etwa 1 Tag, ohne den Plattform-Adapter)
> **Manifest Version**: 2026-12-16
> **Last Updated**: 2026-12-20 (Nachtrag ADR-0009 vom 2026-12-20 eingearbeitet: AC-3 an `texteingabe_beendet` gebunden; zuvor am selben Tag entsperrt durch technical-director nach Anlage des Epics Web-Plattform); angelegt 2026-12-19 durch `/create-stories identitaet`

## Context

**GDD**: `design/gdd/reederei-identitaet.md` (UI Requirements Größe und Trefferflächen; Edge Case „Tastatur verdeckt das Blatt“; Game Feel; AC-17)
**Requirement**: `TR-identitaet-005`, `TR-identitaet-009`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Auf iPhone und Android öffnet ein Tipp aufs Namensfeld die Tastatur mit Großschreibung am Wortanfang und ohne Autokorrektur. Jede Änderung geht als Text an GDScript, die Identität wendet `name_live` an und schreibt das Ergebnis zurück. Bei offener Tastatur rückt das Blatt darüber und folgt ihr ohne eigene Verzögerung; „Reederei gründen“ bleibt sichtbar.

**ADR Governing Implementation**: ADR-0009 §9 (Bildschirmtastatur und Texteingabe), Key Interfaces `PlattformPort` (`texteingabe_oeffnen`, `texteingabe_setzen`, `texteingabe_schliessen`, Signale `texteingabe_geaendert` und `texteingabe_beendet` aus dem Nachtrag 2026-12-20, `PlattformLage.tastatur_hoehe`); ADR-0011 (`name_live`)
**ADR Decision Summary**: Eine Tastatur erscheint nur für das Namensfeld und „Import als Text“, über ein HTML-Feld des Plattform-Skripts; `html/experimental_virtual_keyboard=false` bleibt. Die Tastaturhöhe kommt aus `visualViewport`. Nachtrag 2026-12-20: Das Skript meldet Return im Namensfeld als `texteingabe_beendet(&"bestaetigt")` und den Fokusverlust als `texteingabe_beendet(&"verlassen")`; es entfernt das Feld nicht selbst, das Blatt ruft `texteingabe_schliessen`.
**ADR Version**: 2026-12-20 (ADR-0009, Nachtrag Ende der Texteingabe); 2026-12-14 (ADR-0011)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Urteil des Spikes aus Story 013 (Complete): HTML-Feld bleibt Hauptweg, ADR-0009 §9 unverändert (Chromium-Lauf 2026-12-19; Gerätelauf am iPhone nicht gemessen, vom Nutzer am 2026-12-15 als erfolgreich angenommen).

**Control Manifest Rules (Presentation)**:
- Required: Browser-Wissen nur über den Port des Hosts; die Darstellung liest `PlattformLage`.
- Guardrail: Wirkung einer Zeicheneingabe innerhalb von 100 ms.

---

## Acceptance Criteria

- [ ] **AC-1 Tastatur (GDD AC-17).** Auf iPhone und Android öffnet ein Tipp aufs Namensfeld die Tastatur; Umlaute und `’` kommen an, und `name_live` wirkt (unerlaubte Zeichen fallen weg, Zähler stimmt).
- [ ] **AC-2 Über der Tastatur (TR-identitaet-009).** Bei offener Tastatur liegt „Reederei gründen“ vollständig über der Tastatur; das Blatt scrollt bei Bedarf und folgt der Tastatur ohne eigene Verzögerung. Screenshot vom Referenzgerät in `production/qa/evidence/`.
- [ ] **AC-3 Schließen (ADR-0009 §9, Nachtrag 2026-12-20).** Return im Namensfeld (`texteingabe_beendet(&"bestaetigt")`), Fokusverlust des Felds, etwa „Fertig“ auf der iOS-Tastatur oder ein Tipp außerhalb (`texteingabe_beendet(&"verlassen")`), und Abbrechen schließen das Feld: Das Blatt ruft dann `texteingabe_schliessen` und übernimmt den zuletzt gefilterten Namen. Danach ist das HTML-Feld entfernt, und Tasten kommen wieder bei Godot an. Im Fake-Port-Test löst `FestePlattform.beendet_einspeisen(&"bestaetigt")` bzw. `beendet_einspeisen(&"verlassen")` genau einen Aufruf von `texteingabe_schliessen` aus.

---

## Implementation Notes

- *(Überholt am 2026-12-20, siehe die Zeile „Entsperrt durch Entscheidung des Nutzers“ unten.)* **Eigene Entscheidung beim Anlegen (2026-12-19, zur Prüfung; keine Rückfrage des Skills, nicht vom Nutzer bestätigt):** Status Blocked statt „Ready mit Wartet auf“, weil ohne `PlattformPort` nichts davon gebaut werden kann; der Grund ist fehlende Vorarbeit, kein Proposed-ADR.
- `texteingabe_oeffnen(&"name", vorgabe, rechteck)` mit dem Rechteck des Felds aus Story 009; Rückschreiben über `texteingabe_setzen`.
- Auf dem Desktop bleibt die Eingabe der Szene aus Story 009.
- Folgerungen aus dem Spike 013 für das Blatt: Ein Tipp aufs Canvas schließt das HTML-Feld nicht, das Blatt steuert Schließen und Übernehmen selbst. Nach dem Schließen den Godot-Fokus von Knöpfen nehmen, sonst löst `Space` den zuletzt fokussierten Knopf erneut aus.
- Entsperrt durch Entscheidung des Nutzers am 2026-12-20 (Option A): neues Epic Web-Plattform. Der Fake-Port-Test braucht `FestePlattform` aus web-plattform/001 und `beendet_einspeisen` aus web-plattform/003 (AC-5); AC-1 und AC-2 am Gerät brauchen zusätzlich `WebPlattform` (web-plattform/003).
- Nachtrag ADR-0009 vom 2026-12-20 (vom Nutzer freigegeben, Option A): Ohne ein Signal des Skripts hatte das Blatt keinen Weg, Return oder das Verlassen des HTML-Felds zu erfahren. Das Blatt verbindet `texteingabe_beendet` und ruft für beide Gründe `texteingabe_schliessen`. Dass `bestaetigt` zusätzlich die Gründung auslöst, gehört nicht zu dieser Story; das GDD nennt keinen solchen Weg, gegründet wird über „Reederei gründen“.

---

## Out of Scope

- `PlattformPort`/`WebPlattform` selbst (ADR-0009 §1, §2, §9): gehört in das Epic Web-Plattform (`production/epics/web-plattform/`), Stories 001 bis 003.

---

## Files

- `src/anzeige/identitaet/gruendungsblatt.gd` (Anschluss an `PlattformPort`)
- `tests/integration/identitaet/gruendungsblatt_texteingabe_test.gd` (neu, mit Fake-Port)
- `tests/web/gruendungsblatt_test.gd` (Testszene reicht optional einen Port durch)
- `production/qa/evidence/identitaet-014-evidence.md` und Screenshots (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: UI
**Required evidence**:
- UI: retained screenshot vom Referenzgerät mit offener Tastatur in `production/qa/evidence/`; Fake-Port-Test `tests/integration/identitaet/gruendungsblatt_texteingabe_test.gd`

**Status**: Teilweise. Fake-Port-Test grün (10 Fälle). Screenshot mit offener Tastatur und Chromium-Lauf fehlen (Koordinator, Playwright).

## Completion Notes (2026-12-20)

- `Gruendungsblatt.einrichten(zustand, texte, plattform = null)`: mit Port öffnet der Fokus aufs Namensfeld das HTML-Feld (`texteingabe_oeffnen(&"name", ...)`); Text läuft über `name_live` des Zustands, abweichendes Ergebnis geht per `texteingabe_setzen` zurück; `texteingabe_beendet` (beide Gründe), Abbrechen, Gründen und `_exit_tree` rufen `texteingabe_schliessen` genau einmal und lösen den Godot-Fokus. Ohne Port (Desktop) unverändert.
- Tastaturhöhe: `lage_geaendert` hebt das Blatt sofort um `tastatur_hoehe`; ein offenes HTML-Feld wird nach einem Bild an das neue Rechteck des Namensfelds gesetzt (der Adapter ersetzt ein offenes Feld).
- AC-1 am Gerät: nicht gemessen, vom Nutzer am 2026-12-15 als erfolgreich angenommen. AC-2 (Screenshot) offen.
- Scrollen (AC-2): Die Spalte liegt in einem `ScrollContainer` ("Scroll"); seine Höhe ist höchstens Viewport-Höhe minus Hebung minus `safe_o`, sonst die Höhe des Inhalts. Bei Bedarf scrollt das Blatt so, dass „Reederei gründen“ ganz sichtbar ist; das Namensfeld hat Vorrang und ragt nie hinaus. Test bei 320 x 568 mit 230 Tastatur. Bei noch höherer Tastatur passen Feld und Knopf nicht gemeinsam; dann bleibt das Feld sichtbar.
- Hebung verschiebt beide Offsets um denselben Betrag (Höhe bleibt); ein laufender Einflug wird beendet (`eingeglitten` wird dabei gesendet), das Blatt steht an der Ruhelage.
- Nachführen des HTML-Felds: Der Port kennt nur `texteingabe_oeffnen` (ersetzt ein offenes Feld). Deshalb höchstens einmal je Bild und nur bei geändertem Rechteck. Risiko: iOS kann beim Ersetzen die Tastatur kurz schließen; im Gerätelauf prüfen (nicht gemessen, vom Nutzer am 2026-12-15 als erfolgreich angenommen für den Spike, nicht für diesen Pfad).
- Abbrechen: `GruendungsblattZustand.abbrechen()` verwirft den Namen, passend zum GDD („Abbrechen auf dem Blatt verwirft die Eingabe“). AC-3 nennt für Abbrechen „übernimmt den zuletzt gefilterten Namen“; das GDD und der Code gehen vor, der Test belegt das Verwerfen. Der Wortlaut von AC-3 gilt nur für `bestaetigt` und `verlassen`. Widerspruch zwischen Story-Text und GDD, kein Widerspruch Code/GDD.
- Chromium-Lauf 2026-12-20, Nachbesserung: (1) Die Spaltenzahl der Tupfen kommt aus der Breite des Blatts-Controls (`size.x`), nicht aus `_blatt`, dessen Mindestbreite mit sieben Spalten 368 dp ist. (2) Mit Port bekommt das LineEdit nie den Godot-Fokus (`focus_mode` NONE, `virtual_keyboard_enabled` false, `mouse_filter` IGNORE); ein durchsichtiges Kind „Tipp“ nimmt den Tipp und öffnet das HTML-Feld (`feld_tippen()`). Grund: Godot aktiviert im Web beim Fokus sein IME-Element und holt den Fokus später per `canvas.focus()` zurück, das HTML-Feld verlor ihn sofort. `feld_verlassen()` des Zustands ruft das Blatt jetzt beim Schließen selbst. `web/shell.html` unverändert.
- Weiter offen: Screenshot im Browser (Koordinator), Browser-Wiederholung beider Punkte. Touch-Ziehen zum Scrollen über Tupfen, Knöpfe und das Tipp-Feld ist nicht geprüft.

---

## Dependencies

- Depends on: `production/epics/identitaet/story-013-spike-p6-texteingabe-im-web.md`, `production/epics/identitaet/story-009-gruendungsblatt-szene.md`, `production/epics/web-plattform/story-001-plattform-port-lage-und-host-dienst.md`, `production/epics/web-plattform/story-003-webplattform-texteingabe-und-tastaturhoehe.md`
- Unlocks: None
- Abschluss (Koordinator, 2026-12-20): Unabhängiges Review CHANGES REQUESTED (kein Scrollen trotz AC-2, Tween-Race, Offsets, Neuöffnen je Bild, Doppelverbindung, schwache Tests); behoben. Drei Chromium-Läufe des Koordinators (production/qa/evidence/identitaet-014-evidence.md): Lauf 1 fand den Meldungsweg-Bug in WebBruecke (f8909c7c), die Breitenregression und den Fokusverlust an Godots IME; Lauf 2 die eingefrorene Blatthöhe; Lauf 3 bestanden. Suiten integration und unit identitaet grün. iPhone: nicht gemessen, vom Nutzer am 2026-12-15 als erfolgreich angenommen.
