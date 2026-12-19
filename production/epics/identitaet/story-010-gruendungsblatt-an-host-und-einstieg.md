# Story 010: Gründungsblatt an Host und Einstieg anschließen (Platzhalter ablösen)

> **Epic**: Reederei-Identität
> **Status**: Blocked — BLOCKED: kein ADR-Weg für die Daten des Blatts vor der Gründung (Hex-Werte der sieben Tupfen, `name_max`, Heimathafen-Text, KI-Namen). Die Presentation-Regel des Manifests (ADR-0007 Implementation Guidelines, ADR-0004 §4) erlaubt Hex-Werte nur über `identitaet_lesen().hausfarbe_hex`, und die Lesesicht ist ohne Welt leer. Erst eine Entscheidung von technical-director mit Nachtrag zu ADR-0007 (und ADR-0004 §4) entsperrt die Story; kein ADR ist Proposed, es fehlt eine Festlegung.
> **Layer**: Presentation
> **Type**: Integration
> **Estimate**: M (etwa 1 Tag)
> **Manifest Version**: 2026-12-16
> **Last Updated**: 2026-12-19 (angelegt durch `/create-stories identitaet`)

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

**ADR Governing Implementation**: ADR-0003 §2 und Key Interfaces (Gründung über `gruendung_bestaetigen`, Seed im Host); ADR-0001 Entscheidung 7 (Ablauf der Gründung im Kern); ADR-0002 §16 (`welt_anlegen`, `welt_angelegt` mit `ok`, `nicht_verfuegbar`, `gescheitert`, `woanders_geoeffnet`); ADR-0007 Implementation Guidelines
**ADR Decision Summary**: Die Bestätigung ruft `Host.gruendung_bestaetigen`; der Host erzeugt den Seed und ruft im nächsten `_process` `Kern.welt_gruenden`. Der Kern bleibt bis `welt_angelegt` in Laden. Bei `gescheitert` verwirft er den Startzustand und bleibt bis zum Neuladen in Laden mit leeren Lesesichten; Identität steht dann in „Schreiben gescheitert“.
**ADR Version**: 2026-12-14 (ADR-0003); 2026-12-13 (ADR-0001); 2026-12-16 (ADR-0002); 2026-12-11 (ADR-0007)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Headless mit Fake-Adapter (verzögerte Bestätigungen) und Fake-Uhr des Hosts, wie in `tests/integration/einstieg/einstieg_gruendung_uebernahme_test.gd`.

**Control Manifest Rules (Presentation / Foundation)**:
- Required: Eine neue Welt wird nur über `Host.gruendung_bestaetigen` angestoßen, nur aus der Bestätigung im Gründungsblatt oder im Bestätigungsstreifen „Neue Welt“.
- Required: Die Hausfarbe wird nur über `identitaet_lesen().hausfarbe_hex` gelesen (Ursache des Blockers für die Tupfen vor der Welt).
- Forbidden: Abbrechen ruft `gruendung_bestaetigen` nie auf.

---

## Acceptance Criteria

- [ ] **AC-1 Produktweg leer.** Bei leerem Speicher in der App (L2), im Tab nach „Im Browser probieren“ (L3) und nach dem Sheet bei L10 zeigt der Produktweg des Hosts die Szene aus Story 009 statt des Platzhalters.
- [ ] **AC-2 Bestätigung.** Der Tipp auf „Reederei gründen“ mit gültigem Namen ruft `Host.gruendung_bestaetigen` genau einmal mit `name_normalisiert`, Schlüssel und Heimathafen; zwei Tipps innerhalb von 50 ms lassen die Generation genau um 1 steigen (GDD AC-13, Teil Doppeltipp, für den leeren Speicher).
- [ ] **AC-3 Abgleiten.** Nach `welt_angelegt` `ok` gleitet das Blatt ab und ruft danach `Einstieg.gruendung_blatt_abgeglitten()`; der Einstieg übernimmt, und die Lesesicht liefert Name und Hausfarbe der Gründung.
- [ ] **AC-4 Schreibfehler (GDD AC-13, letzter Teil).** Lässt der Fake-Speicher das Schreiben scheitern, zeigt der Einstieg „Speichern nicht möglich“, das Journal hat 0 Einträge, nach „Verstanden“ ist die Lesesicht leer, und kein Bedienelement öffnet das Blatt bis zum Neuladen.

---

## Implementation Notes

- **Eigene Entscheidung beim Anlegen (2026-12-19, zur Prüfung; keine Rückfrage des Skills, nicht vom Nutzer bestätigt):** Status Blocked statt Ready, weil der naheliegende Weg (Host reicht `Darstellung.hausfarben()` an das Blatt) gegen eine Forbidden/Required-Regel des Manifests verstößt. Vorschlag für den Nachtrag: Das Gründungsblatt erhält vor der Welt ein unveränderliches Wertobjekt aus Regeldaten (`hausfarben`, `spieler_heimathafen`), Klasse B (`name_max`, `ki_name`) und den Hex-Werten, gebaut vom Host; einzige Ausnahme von „nur über `identitaet_lesen()`“. Die Entscheidung trifft technical-director, nicht diese Story.
- Bei L10 (`nicht_verfuegbar`) gilt die Gründung ohne Platzbestätigung (States, „Gründung“): Abgleiten ebenfalls nach `welt_angelegt`.
- `woanders_geoeffnet` regelt der Spielstand (Sperre), nicht das Blatt.

---

## Out of Scope

- Story 011: Abbrechen und die Wege über „neue Welt“.
- Bestätigungsstreifen „Neue Welt“ (UX-Spec `spielstand.md`, SP4): keine Story, Besitzer Spielstand und Entscheidungs-Oberfläche.

---

## Files

- `src/host/host.gd` (Szene des Blatts im Produktweg, Daten an das Blatt)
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

- Depends on: `production/epics/identitaet/story-009-gruendungsblatt-szene.md`, `production/epics/einstieg/story-010-uebernahme-nach-gruendung.md`, `production/epics/einstieg/story-005-speichern-nicht-moeglich-ohne-speicher.md`
- Wartet auf (ohne Story, blockierend): Entscheidung technical-director zum Datenweg des Blatts vor der Welt (Nachtrag ADR-0007, ADR-0004 §4)
- Unlocks: Story 011; Ablösung der Platzhalter in den Stories 005, 008 und 010 des Einstiegs
