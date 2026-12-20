# Story 010: Gründungsblatt an Host und Einstieg anschließen (Platzhalter ablösen)

> **Epic**: Reederei-Identität
> **Status**: Complete
> **Layer**: Presentation
> **Type**: Integration
> **Estimate**: M (etwa 1 Tag)
> **Manifest Version**: 2026-12-19
> **Last Updated**: 2026-12-20 (Review-Änderungen eingearbeitet, In Review); 2026-12-20 (Nachtrag ADR-0014 vom 2026-12-20 eingearbeitet: Host übergibt `IdentitaetRegeldaten` und `WeltLeser` aus dem `LadeBefund`); 2026-12-19 (angelegt durch `/create-stories identitaet`; am selben Tag durch technical-director nach Annahme von ADR-0014 entsperrt)

## Context

**GDD**: `design/gdd/reederei-identitaet.md` (Regeln 2, 7; States „Gründung“, „Gegründet“, „Schreiben gescheitert“; Edge Cases Doppeltipp und „Schreiben scheitert“; AC-13 Teile Doppeltipp und Schreibfehler)
**Requirement**: `TR-identitaet-007`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Gegenstücke existieren schon und warten auf das Blatt:
- `Host.gruendung_bestaetigen(name, hausfarbe, heimathafen) -> bool` (`src/host/host.gd`): merkt die Gründung vor und liefert `false`, wenn schon eine vorgemerkt oder offen ist (zweite Sperre gegen Doppeltipp).
- `Einstieg.gruendung_blatt_abgeglitten()` (`src/anzeige/einstieg/einstieg.gd`): bisher ruft es nur der Test; der Einstieg übernimmt erst nach `welt_angelegt` `ok`, Live und diesem Aufruf.
- `Einstieg.darf_gruendungsblatt_oeffnen()`, `gruendungsblatt_oeffnen()`, `anleitung_verlassen()` und `Verteilung.Bildschirm.GRUENDUNGSBLATT` (Bildschirmwechsel über `bildschirm_gewechselt`).
- `HostGruendung` verdrahtet die `SpielstandGruendung` im Produktions-Host (Befund aus einstieg/005 über einstieg/006 und einstieg/010 gelöst).
- Platzhalter für das Blatt in einstieg/005 (AC-1, AC-2), einstieg/008 (AC-1) und einstieg/010 (AC-3, „Wartet auf“). Diese Stories werden hier nicht geändert; ihre Platzhalter werden durch die echte Szene ersetzt.

**ADR Governing Implementation**: ADR-0014 (Entscheidungen 4 und 5: Host baut `IdentitaetGruendungsdaten` einmal nach dem Laden und übergibt es beim Öffnen an das Blatt; Hex-Ausnahme); ADR-0003 §2 und Key Interfaces (Gründung über `gruendung_bestaetigen`, Seed im Host); ADR-0001 Entscheidung 7 (Ablauf der Gründung im Kern); ADR-0002 §16 (`welt_anlegen`, `welt_angelegt` mit `ok`, `nicht_verfuegbar`, `gescheitert`, `woanders_geoeffnet`); ADR-0007 Implementation Guidelines
**ADR Decision Summary**: Der Host ruft nach erfolgreichem Laden der Regeldaten einmal `IdentitaetGruendungsdaten.bauen` aus `LadeBefund` (`identitaet_regeldaten` als `IdentitaetRegeldaten`, `regeln.welt` als `WeltLeser`, Nachtrag 2026-12-20; dazu `darstellung.hausfarben()`, `name_max` aus den Stellschrauben von Identität, KI-Vergleichsformen, solange `ki_name` fehlt eine leere Liste), hält das Objekt bis zum Neuladen und übergibt es beim Öffnen des Gründungsblatts an dieses und an nichts sonst; bei `verstoss_a` wird es nicht gebaut. Das Blatt gibt `heimathafen()` unverändert an `gruendung_bestaetigen`. Die Bestätigung ruft `Host.gruendung_bestaetigen`; der Host erzeugt den Seed und ruft im nächsten `_process` `Kern.welt_gruenden`. Der Kern bleibt bis `welt_angelegt` in Laden. Bei `gescheitert` verwirft er den Startzustand und bleibt bis zum Neuladen in Laden mit leeren Lesesichten; Identität steht dann in „Schreiben gescheitert“.
**ADR Version**: 2026-12-20 (ADR-0014, Accepted 2026-12-19, Nachtrag Signatur von `bauen` 2026-12-20); 2026-12-14 (ADR-0003); 2026-12-13 (ADR-0001); 2026-12-16 (ADR-0002); 2026-12-11 (ADR-0007)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Headless mit Fake-Adapter (verzögerte Bestätigungen) und Fake-Uhr des Hosts, wie in `tests/integration/einstieg/einstieg_gruendung_uebernahme_test.gd`.

**Control Manifest Rules (Presentation / Foundation)**:
- Required: Eine neue Welt wird nur über `Host.gruendung_bestaetigen` angestoßen, nur aus der Bestätigung im Gründungsblatt oder im Bestätigungsstreifen „Neue Welt“.
- Required: Die Hausfarbe wird nur über `identitaet_lesen().hausfarbe_hex` gelesen; einzige Ausnahme ist das Gründungsblatt, das die Hex-Werte seiner Tupfen aus `IdentitaetGruendungsdaten.hausfarbe_hex` liest (Hex-Ausnahme, ADR-0014 §5).
- Required: Der Host übergibt `IdentitaetGruendungsdaten` nur an das Gründungsblatt; Kern, Fachsysteme, Spielstand und andere Darstellungsteile erhalten es nicht (ADR-0014).
- Forbidden: Die Darstellung erhält nie `HausfarbenLeser`, `Darstellung` oder `LadeBefund`; das Blatt nimmt den Heimathafen nie aus einer Lesesicht der alten Welt (ADR-0014).
- Forbidden: Abbrechen ruft `gruendung_bestaetigen` nie auf.

---

## Acceptance Criteria

- [ ] **AC-1 Produktweg leer.** Bei leerem Speicher in der App (L2), im Tab nach „Im Browser probieren“ (L3) und nach dem Sheet bei L10 zeigt der Produktweg des Hosts die Szene aus Story 009 statt des Platzhalters.
- [ ] **AC-2 Bestätigung.** Der Tipp auf „Reederei gründen“ mit gültigem Namen ruft `Host.gruendung_bestaetigen` genau einmal mit `name_normalisiert`, Schlüssel und Heimathafen; zwei Tipps innerhalb von 50 ms lassen die Generation genau um 1 steigen (GDD AC-13, Teil Doppeltipp, für den leeren Speicher).
- [ ] **AC-3 Abgleiten.** Nach `welt_angelegt` `ok` gleitet das Blatt ab und ruft danach `Einstieg.gruendung_blatt_abgeglitten()`; der Einstieg übernimmt, und die Lesesicht liefert Name und Hausfarbe der Gründung.
- [ ] **AC-4 Schreibfehler (GDD AC-13, letzter Teil).** Lässt der Fake-Speicher das Schreiben scheitern, zeigt der Einstieg „Speichern nicht möglich“, das Journal hat 0 Einträge, nach „Verstanden“ ist die Lesesicht leer, und kein Bedienelement öffnet das Blatt bis zum Neuladen.
- [ ] **AC-5 Datenweg (ADR-0014 V5, V6).** Der Host baut `IdentitaetGruendungsdaten` einmal nach dem Laden und übergibt es beim Öffnen des Blatts; die Bestätigung ruft `gruendung_bestaetigen` mit dem Heimathafen aus dem Wertobjekt. Ein Scan zeigt: `IdentitaetGruendungsdaten` kommt nur in `src/systeme/identitaet/`, `src/host/` und `src/anzeige/identitaet/` vor, nicht in `src/kern/`; `HausfarbenLeser` und `LadeBefund` kommen in `src/anzeige/` nicht vor; kein Literal `#40D0B0` und kein Literal `minze` als Vorwahl in `src/anzeige/identitaet/`; kein `preload` oder `load` eines Pfads unter `src/systeme/` in `src/anzeige/`.

---

## Implementation Notes

- **Entschieden durch ADR-0014 (Accepted 2026-12-19):** Der frühere Blocker (kein Datenweg des Blatts vor der Welt) ist aufgehoben. Das Wertobjekt `IdentitaetGruendungsdaten` mit `bauen` legt Story 008 an; diese Story verdrahtet es im Host. Nach dem Nachtrag zu ADR-0014 vom 2026-12-20 (vom Nutzer freigegeben, Option A) ruft der Host `IdentitaetGruendungsdaten.bauen(befund.identitaet_regeldaten, befund.regeln.welt, darstellung.hausfarben(), name_max, PackedStringArray())`; ein `Regeldaten`-Objekt übergibt er nicht, weil `Regeldaten.abschnitt(&"identitaet")` `null` liefert. `name_max` kommt aus `LadeBefund.identitaet_stellschrauben` (Story 003); die KI-Vergleichsformen sind eine leere Liste, bis das Epic KI-Reederei `ki_name` liefert (ADR-0014 Entscheidung 3).
- Den Fall „neue Welt“ (Story 011) bedient dasselbe Objekt; diese Story deckt den leeren Speicher.
- Bei L10 (`nicht_verfuegbar`) gilt die Gründung ohne Platzbestätigung (States, „Gründung“): Abgleiten ebenfalls nach `welt_angelegt`.
- `woanders_geoeffnet` regelt der Spielstand (Sperre), nicht das Blatt.

---

## Out of Scope

- Story 011: Abbrechen und die Wege über „neue Welt“.
- Bestätigungsstreifen „Neue Welt“ (UX-Spec `spielstand.md`, SP4): keine Story, Besitzer Spielstand und Entscheidungs-Oberfläche.

---

## Files

- `src/host/host.gd` (Szene des Blatts im Produktweg; ruft `IdentitaetGruendungsdaten.bauen` einmal nach dem Laden und übergibt das Objekt an das Blatt)
- `src/systeme/identitaet/identitaet_gruendungsdaten.gd` (angelegt in Story 008; hier nur genutzt)
- `src/anzeige/identitaet/gruendungsblatt.gd`
- `tests/integration/identitaet/gruendungsblatt_gruendung_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/identitaet/gruendungsblatt_gruendung_test.gd` — must exist and pass

**Status**: [x] Created — `tests/integration/identitaet/gruendungsblatt_gruendung_test.gd` (20 Fälle, alle grün; `test_ac4_nach_verstanden_ist_die_lesesicht_leer` war rot wegen des Kern-Widerspruchs und ist beim Lauf nach dem Review grün, vermutlich durch die Kern-Bahn). Grün: `tests/unit/identitaet`, `tests/integration/host`, `tests/unit/host`, `tests/integration/einstieg`, `tests/unit/einstieg`, `tests/unit/simulationskern`. Screenshot und Browserlauf (L2, L3, L10): offen, Koordinator.

---

## Dependencies

- Depends on: `production/epics/identitaet/story-009-gruendungsblatt-szene.md`, `production/epics/identitaet/story-008-gruendungsblatt-zustand.md`, `production/epics/einstieg/story-010-uebernahme-nach-gruendung.md`, `production/epics/einstieg/story-005-speichern-nicht-moeglich-ohne-speicher.md`
- Unlocks: Story 011; Ablösung der Platzhalter in den Stories 005, 008 und 010 des Einstiegs

---

## Completion Notes

**Umgesetzt (2026-12-20):**
- `src/host/host.gd`: Eingaben `gruendungsblatt_texte_roh` (Startfehler `FEHLER_DATEI_FEHLT` bzw. `FEHLER_GRUENDUNGSBLATT`); `Ergebnis.gruendungsdaten`, `gruendungsblatt`, `gruendungsblatt_abdeckung`. `IdentitaetGruendungsdaten.bauen` läuft einmal nach dem Laden (bei `verstoss_a` und ohne Identitätsdaten `null`, KI-Vergleichsformen leer). Das Blatt öffnet bei `bildschirm_gewaehlt` oder `bildschirm_gewechselt` mit `GRUENDUNGSBLATT` (L2, L3 nach Anleitung, L10 nach Sheet), Fall `LEER`. `gruenden_getippt` ruft `gruendung_bestaetigen`. Nach `welt_angelegt` `ok` oder `nicht_verfuegbar` gleitet es ab und meldet `gruendung_blatt_abgeglitten()`. Jeder andere Bildschirm entfernt es. Die Abdeckung hat `mouse_filter` STOP (modal, durch einen Test belegt). Den Plattform-Port reicht der Host nur weiter, wenn er kein `DesktopPlattform` ist.
- `gruendungsblatt.gd` blieb unverändert.

**Widerspruch 1 (Kern):** ADR-0001, ADR-0002 und ADR-0014 verlangen bei `gescheitert` leere Lesesichten. `GruendungAblauf._beenden` setzt dort nur die Sperre, der Startzustand der Fachsysteme bleibt, und `identitaet_lesen().name` liefert den Namen. Der rote Test bleibt, bis eine eigene Bahn `src/kern/gruendung_ablauf.gd` behebt. Betrifft den Teil „nach Verstanden ist die Lesesicht leer“ von AC-4.

**Widerspruch 2 (Generation):** „Die Generation steigt um 1“ in AC-2 meint die im Adapter beanspruchte Generation (Transaktion `beanspruchen`, Marke). `SpeicherBruecke.generation()` bleibt über die Sitzung konstant. Der Test zählt deshalb die `beanspruchen`-Einträge im Protokoll des Fake-Adapters (Differenz 1 bei zwei Tipps).

**Folgearbeit:**
- Die Platzhalter in einstieg/005 (AC-1, AC-2), einstieg/008 (AC-1) und einstieg/010 (AC-3) bleiben. Sie gehören nicht zu dieser Story.
- Browserlauf und Screenshot in `production/qa/evidence/` (L2, L3, L10), durch den Koordinator.
- KI-Vergleichsformen sind leer, bis `ki_name` existiert (ADR-0014 Entscheidung 3).
- Story 011 deckt die Fälle „neue Welt“ und Abbrechen ab.

**Review-Änderungen (2026-12-20):**
1. Ablehnung durch den Kern: `Kern.welt_gruenden` liefert -1 erreichbar bei `not _gestartet`, `welt_seed < 0` (kern.gd:726-731; vom Host nie, der Seed ist 32 Bit ohne Vorzeichen), und im Ablauf bei `_offen or _gesperrt` (gruendung_ablauf.gd:77-79; gesperrt nach `gescheitert` oder L11). Der Host meldet die Ablehnung jetzt als `welt_angelegt(&"gescheitert")` an den Einstieg: Sheet „Speichern nicht möglich“, Blatt entfernt, kein Bedienelement öffnet es wieder. Test: `test_ablehnung_des_kerns_folgt_dem_weg_gescheitert`.
2. Fehlen Gründungsdaten oder Unicode-Tabellen, ist das jetzt ein Startfehler `FEHLER_GRUENDUNGSBLATT` (kein stummes Stehenbleiben).
3. `einstieg.gd`: Im Fall L10 wechselt der Einstieg bei Live erst nach `gruendung_blatt_abgeglitten`, wenn das Blatt steht. Test: `test_l10_wechselt_erst_nach_dem_abgleiten`. Folge: Drei Tests anderer Stories mussten das Abgleiten des Blatts ergänzen, weil jetzt das echte Blatt steht: `tests/unit/einstieg/einstieg_ohne_speicher_test.gd` (Aufruf `gruendung_blatt_abgeglitten()` nach `sheet_schliessen()`), `tests/integration/einstieg/einstieg_gruendung_uebernahme_test.gd` (ebenso), `tests/integration/host/host_gruendung_produktion_test.gd` (wartet auf den Wechsel nach KARTE). Das ist kein Eingriff in deren Inhalt, nur die Reihenfolge der Platzhalter-Ablösung.
4. Scan in `gruendungsblatt_gruendung_test.gd` (`test_ac5_scan_anzeige`): kein `HausfarbenLeser` und `LadeBefund` in `src/anzeige/`, kein `preload` oder `load` aus `src/systeme/` dort, kein `#40D0B0` oder `minze` in `src/anzeige/identitaet/`; dazu der bestehende Scan auf `IdentitaetGruendungsdaten`.
5. Spy: `test_ac2_argumente_der_bestaetigung` liest die vorgemerkte `Gruendung` des Hosts (Name normalisiert, Schlüssel, Heimathafen).
6. Reihenfolge Abdeckung vor Blatt: `test_abdeckung_liegt_vor_dem_blatt`.
7. Neue Tests: fehlende Pflichtdatei, ungültige Texte, `verstoss_a` ohne Daten und Blatt, Hex der Tupfen aus `IdentitaetGruendungsdaten`.
8. Folgearbeit: Startfehler nach `starten` lassen den Bildschirm leer. Das ist das bestehende Muster des Hosts (kein Fehlerbildschirm); eine eigene Story sollte einen Fehlerbildschirm bauen.
9. `Gruendungsblatt._blatt_heben` sendet `eingeglitten`, wenn es den laufenden Einflug beendet. Das bleibt: Nach `kill()` feuert `finished` des Tweens nie, das Blatt steht aber an seiner Ruhelage; ohne das Signal fehlte Hörern die Meldung „steht“. Keine Codeänderung.
10. Geprüft: `gruendungsblatt_zustand.gd` liest Hex nur über `_daten.hausfarbe_hex` (`tupfen_hex`), speichert nirgends einen Hex-Wert und rechnet nie Schlüssel in Hex um; `gruendungsblatt.gd:458` färbt den Tupfen mit diesem Wert.
- Abschluss (Koordinator, 2026-12-20): Unabhängiges Review CHANGES REQUESTED (Ablehnung des Kerns ließ das Blatt in „Wird gegründet“ hängen, stummer Pfad ohne Daten, L10 ohne Abgleiten, vier fehlende Scan-Prüfungen, Testlücken); behoben. Kern-Fehler gegen ADR-0001 Entscheidung 7 (Startzustand nach gescheitert sichtbar) mit Hook Fachsystem.startzustand_verwerfen behoben, zunächst für Identität. Browserlauf Produktweg L2/L3/Gründung bestanden (production/qa/evidence/identitaet-010-evidence.md). Suiten identitaet, host, einstieg, simulationskern grün. Folgearbeit: startzustand_verwerfen für die übrigen Fachsysteme, Schiffe und Engpass leeren ihren Zustand in startzustand_anlegen nicht, Hook in ADR-0005 nachtragen, Spielstand wird nach Neuladen nicht weiter gesichert (platz_schreiben -1), Platzhalter einstieg/005, 008, 010, Fehlerbildschirm nach Startfehlern.
