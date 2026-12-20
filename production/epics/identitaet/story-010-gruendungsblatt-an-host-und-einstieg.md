# Story 010: Gründungsblatt an Host und Einstieg anschließen (Platzhalter ablösen)

> **Epic**: Reederei-Identität
> **Status**: Ready
> **Layer**: Presentation
> **Type**: Integration
> **Estimate**: M (etwa 1 Tag)
> **Manifest Version**: 2026-12-19
> **Last Updated**: 2026-12-20 (Nachtrag ADR-0014 vom 2026-12-20 eingearbeitet: Host übergibt `IdentitaetRegeldaten` und `WeltLeser` aus dem `LadeBefund`); 2026-12-19 (angelegt durch `/create-stories identitaet`; am selben Tag durch technical-director nach Annahme von ADR-0014 entsperrt)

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

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/identitaet/story-009-gruendungsblatt-szene.md`, `production/epics/identitaet/story-008-gruendungsblatt-zustand.md`, `production/epics/einstieg/story-010-uebernahme-nach-gruendung.md`, `production/epics/einstieg/story-005-speichern-nicht-moeglich-ohne-speicher.md`
- Unlocks: Story 011; Ablösung der Platzhalter in den Stories 005, 008 und 010 des Einstiegs
