# Story 005: Speichern nicht möglich (L10) und Zustand Ohne Speicher

> **Epic**: Einstieg
> **Status**: Complete
> **Layer**: Presentation
> **Type**: Integration
> **Estimate**: M (etwa 1 Tag)
> **Manifest Version**: 2026-12-16
> **Last Updated**: 2026-12-19 (Umsetzung durch Bahn K, In Review)

## Context

**GDD**: `design/gdd/einstieg.md` (Regel 2 Zeile L10; Edge Cases „Speichern nicht möglich“; States and Transitions „Ohne Speicher“)
**Requirement**: `TR-einstieg-005`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Fehlt IndexedDB oder scheitert das Beanspruchen der Generation auch beim zweiten Versuch, endet das Laden mit L10. Der Einstieg zeigt das Sheet „Speichern nicht möglich“ (UX-Spec `spielstand.md`, SP4), danach das Gründungsblatt wie bei „leer“. Die gegründete Welt lebt nur im Arbeitsspeicher; der Kern läuft, Kommandos werden mit `nicht_gesichert` abgelehnt, und die Karte trägt ein Hinweisband.

**ADR Governing Implementation**: ADR-0002 §9 Schritt 2 und §17 (zweiter Versuch, danach nie schreiben bis zum Neuladen; `ursache` nur fürs Protokoll); ADR-0003 §2 (Gründung über `gruendung_bestaetigen`)
**ADR Decision Summary**: L10 hat den Port-Wert `nicht_verfuegbar`. Nach gescheitertem Beanspruchen bleibt der Spielstand für die ganze Sitzung ohne Speicher und schreibt nie, auch wenn die Datenbank später antwortet. Bildschirm, Texte und Zustände sind für `keine_datenbank` und `beanspruchen_gescheitert` gleich.
**ADR Version**: 2026-12-16 (ADR-0002, Last Verified); 2026-12-14 (ADR-0003)

**Engine**: Godot 4.7.2 | **Risk**: MEDIUM
**Engine Notes**: Headless über den Fake-Adapter mit fehlender Datenbank (ADR-0002 §14); kein Gerätetest in dieser Story.

---

## Acceptance Criteria

- [x] **AC-1 Ablauf.** Meldet der Spielstand L10 (Fake-Adapter ohne Datenbank, ebenso mit zweimal gescheitertem Beanspruchen), steht das Sheet „Speichern nicht möglich“; nach dem Schließen steht das Gründungsblatt (Platzhalter, solange Reederei-Identität kein Blatt hat). Beide Ursachen zeigen denselben Bildschirm.
- [x] **AC-2 Ohne Speicher.** Nach der Bestätigung der Gründung über `Host.gruendung_bestaetigen` geht der Kern nach Live, der Einstieg in den Zustand „Ohne Speicher“ (Karte-Platzhalter mit Hinweisband), und der Fake-Adapter erhält bis zum Ende des Tests keinen Schreibaufruf. Ein Spielerkommando wird mit `nicht_gesichert` abgelehnt.
- [x] **AC-3 Kein zweiter Weg.** Im Zustand „Ohne Speicher“ öffnet kein Bedienelement des Einstiegs das Gründungsblatt erneut; erst ein Neuladen setzt den Zustand zurück.

---

## Implementation Notes

- Den Schreibschutz trägt der Spielstand (ADR-0002 §17); der Einstieg prüft ihn nur im Test über den Fake-Adapter, er baut keinen eigenen.
- Hinweisband und Sheet sind Platzhalter; der Text des Bands steht in `assets/data/darstellung/einstieg_texte.json` (Key `hinweisband_ohne_speicher`), geprüft von `EinstiegTexte`. Ihr Aussehen kommt mit der Entscheidungs-Oberfläche.

---

## Out of Scope

- Schreibfehler nach einer Gründung mit Speicher (GDD Regel 4, Story 010)
- Gründungsblatt selbst (Epic Reederei-Identität)

---

## Files

- `src/anzeige/einstieg/einstieg.gd` (Zustand Ohne Speicher)
- `tests/integration/einstieg/einstieg_ohne_speicher_test.gd` (neu)
- `tests/unit/einstieg/einstieg_ohne_speicher_test.gd` (neu, Logik des Zustands)
- `src/anzeige/einstieg/einstieg_texte.gd` (neu, prüft die Textdatei)
- `assets/data/darstellung/einstieg_texte.json` (neu, Key `hinweisband_ohne_speicher`)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/einstieg/einstieg_ohne_speicher_test.gd` — must exist and pass

**Status**: [x] Created; Integrationstest mit 4 Tests grün, Unit-Test mit 12 Tests grün (2026-12-19)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Dependencies

- Depends on: `production/epics/einstieg/story-004-verteilung-l1-bis-l10.md`
- Abhängigkeit für den Produktweg von AC-2: einstieg/006 (Host-Verdrahtung der Gründung durch Bahn E), erledigt, siehe Completion Notes
- Wartet auf (ohne Story, nicht blockierend): Gründungsblatt aus Reederei-Identität; bis dahin Platzhalter
- Unlocks: Story 010

---

## Completion Notes

**Umgesetzt (2026-12-19, Bahn K; Review durch den Koordinator steht aus)**

- `Einstieg` trägt den Zustand: `zustand()`, `bildschirm()`, `hinweisband()`, `sheet_schliessen()`, `kern_ist_live()`, `darf_gruendungsblatt_oeffnen()`, `gruendungsblatt_oeffnen()`, dazu die Signale `bildschirm_gewechselt` und `zustand_gewechselt`. Der Einstieg fragt den Kern nie; die Darstellung ruft `kern_ist_live()`, sobald der Kern Live meldet.
- Hinweisband: Text datengetrieben aus `assets/data/darstellung/einstieg_texte.json` (String, Key `hinweisband_ohne_speicher`), geprüft von `EinstiegTexte` (fehlendes oder leeres Feld ergibt `null`, kein stiller Ersatz). `Einstieg.hinweisband()` liefert einen `String`. Aussehen kommt mit der Entscheidungs-Oberfläche.
- Review-Fix: `darf_gruendungsblatt_oeffnen()` ist bei offenem Sheet `false` (Test `test_gruendungsblatt_oeffnen_bei_offenem_sheet_liefert_false_und_das_sheet_bleibt_offen`, vor dem Fix rot gesehen). `sheet_schliessen()` nach `kern_ist_live()` ändert nichts (Test vorhanden, Invariante im Doc-Kommentar).
- Der Integrationstest belegt den Journal-Weg über einen Zähler an `SpeicherBruecke.journal_anhaengen` (genau ein Aufruf, Grund `nicht_gesichert`, kein Schreibvorgang am Adapter).
- AC-1: `test_ac1_l10_zeigt_sheet_und_danach_das_gruendungsblatt` und `test_ac1_beide_ursachen_zeigen_denselben_bildschirm`. Beide Ursachen laufen über Host und Spielstand: `FakeAdapter.ohne_datenbank()` (Ursache `keine_datenbank`) und ein Adapter, dessen Beanspruchen-Aufträge 1 und 3 mit ONABORT scheitern (Ursache `beanspruchen_gescheitert`). Der Test prüft beide Ursachen am `LadeErgebnis` und gleichen Bildschirm, Zustand und Folge.
- AC-2: `test_ac2_nach_der_gruendung_ohne_speicher_schreibt_nichts_und_lehnt_kommandos_ab` (Engpass `grundsatz_setzen` `am_kai` auf `dichter_takt`, besteht `kommando_pruefen`, wird erst im Journal-Weg mit `nicht_gesichert` abgelehnt; `schreibvorgaenge() == 0`).
- AC-3: `test_ac3_ohne_speicher_oeffnet_nichts_das_gruendungsblatt_erneut` und, als Logik, `test_ohne_speicher_oeffnet_kein_bedienelement_das_gruendungsblatt`. "Neuladen setzt zurück" ist nur durch ein neues `Einstieg`-Objekt belegt (`test_neues_einstieg_objekt_setzt_den_zustand_zurueck`).

**Widerspruch / offen**

- `Host.produktions_eingaben` verdrahtet keine `SpielstandGruendung` in die `SpeicherBruecke` (`src/host/host.gd:281`, `SpeicherBruecke.new(stand, null, ...)`). Mit dem Produktions-Host kommt `Host.gruendung_bestaetigen` daher nie nach Live (`welt_anlegen` liefert -1). Der Integrationstest baut die Verdrahtung selbst (eigene `SpielstandGruendung` mit `ohne_speicher = true` und eigene Brücke in `eingaben_anpassen`). Die Host-Verdrahtung kommt in einer Host-Story nach (vermutlich einstieg/010); `src/host/*` wurde hier nicht angefasst.
- Ebenfalls Host-Verdrahtung: Der Host muss `Einstieg` an `geladen` hängen (`auf_ladeergebnis`) und nach Live `kern_ist_live()` rufen. Der Test macht beides von Hand.
- Produktweg (einstieg/006, Bahn E, 2026-12-19): Der Integrationstest läuft ohne Handverdrahtung von Gründung, `auf_ladeergebnis` und `kern_ist_live`. `HostGruendung` aus `Host.produktions_eingaben` gründet (mit `ohne_speicher` nach L10), der Einstieg des Hosts hängt am Ladebildschirm, und `Host._process` ruft nach Live `kern_ist_live()` einmal. Der Test ersetzt nur Uhr, Scheiben und Adapter und setzt eine `SpeicherBruecke`-Unterklasse ein, die `journal_anhaengen` zählt (mit der Gründung und den Modulen des Hosts).
- Hinweis zum Host: Meldet der Host Live, solange das Sheet noch offen ist, bleibt `kern_ist_live()` wirkungslos und kommt nicht erneut (`_live_gemeldet`). Im Produkt schließt das Sheet vor der Gründung, der Test schließt es deshalb vor `gruendung_bestaetigen`.
- Kein Bild-AC; für den Web-Export gibt es keine Szene (Platzhalter ohne Oberfläche).

**Offene Fragen (nicht gebaut)**

- Zustand „Wartet auf Live“ (GDD `einstieg.md`, States and Transitions, Zeile 106): Heute geht der Einstieg direkt nach `kern_ist_live()` in „Ohne Speicher“; das Abgleiten des Blatts ist nicht abgebildet.
- Teil 1 nach Live in „Ohne Speicher“ (5 Schritte, Hinweisband erst nach Teil 1 tippbar): gehört zu den Führungs-Stories.
- „Spielstand importieren“ im Zustand „Ohne Speicher“ gesperrt mit 40 % und dem Grund „In diesem Fenster wird nichts gesichert.“ (UX `einstieg.md` Zeile 583, EI-UX-AC-18): Gründungsblatt-Oberfläche, nicht gebaut.

Abschluss (Koordinator, 2026-12-19): Review CHANGES REQUESTED (Sperre bei offenem Sheet, Texte aus Daten) behoben, Test ohne den Fix rot gesehen. Integrationstest läuft über den Produktweg aus einstieg/006 (HostGruendung, Einstieg am Ladebildschirm, `kern_ist_live` aus `Host._process`); beide L10-Ursachen, Journal ohne Schreibvorgang. Nachlauf: tests/unit/einstieg und tests/integration/einstieg grün, volle Suite vor dem Commit grün (3600 Fälle). Offen als Folgearbeit: meldet der Host Live bei noch offenem Sheet, bleibt `kern_ist_live()` wirkungslos und „Ohne Speicher“ wird nie erreicht (Reihenfolge-Regel für die Darstellung); „Wartet auf Live“, Teil 1 nach Live, gesperrtes „Spielstand importieren“. Status Complete.
