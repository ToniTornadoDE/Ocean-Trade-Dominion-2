# Story 008: Zustand des Gründungsblatts (headless): Feld, Zähler, Hinweis, Tupfen, Knopf

> **Epic**: Reederei-Identität
> **Status**: Ready
> **Layer**: Presentation
> **Type**: Logic
> **Estimate**: M (etwa 1 Tag)
> **Manifest Version**: 2026-12-16
> **Last Updated**: 2026-12-19 (angelegt durch `/create-stories identitaet`)

## Context

**GDD**: `design/gdd/reederei-identitaet.md` (Regeln 2, 3, 4, 5, 7; UI Requirements „Abbrechen“; AC-1, AC-5, Logikteil von AC-19)
**Requirement**: `TR-identitaet-006` (Anwendung der Namensformeln), `TR-identitaet-007` (Bereitstellen der Gründungsparameter)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Bisher steht für das Gründungsblatt im Einstieg nur ein Platzhalter (`Verteilung.Bildschirm.GRUENDUNGSBLATT`; einstieg/005 AC-1, einstieg/008 AC-1, einstieg/010). Diese Story baut den Zustand des Blatts ohne Knoten, damit er headless prüfbar ist: Namensfeld mit `name_live`, Zähler „n / name_max“, genau ein Hinweis, Tupfenwahl, Sperre von „Reederei gründen“ und die Gründungsparameter. Die Szene folgt in Story 009, der Anschluss an Host und Einstieg in Story 010.

**ADR Governing Implementation**: ADR-0007 (Lesewege der Darstellung; Identität (UI) erhält keinen `KommandoPort`; Gründung nur aus der Bestätigung); ADR-0011 (Formeln über `UnicodeNamen`)
**ADR Decision Summary**: Die Darstellung liest nur Lesesichten und schreibt nie in den Zustand; Identität (UI) sendet keine Kommandos. Eine neue Welt entsteht nur aus der Bestätigung über `Host.gruendung_bestaetigen`; Abbrechen ruft den Dienst nie.
**ADR Version**: 2026-12-11 (ADR-0007); 2026-12-14 (ADR-0011)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Reine `RefCounted`-Klasse ohne Knoten; Signale typisiert.

**Control Manifest Rules (Presentation)**:
- Required: Eine neue Welt wird nur über `Host.gruendung_bestaetigen` angestoßen, nur aus der Bestätigung im Gründungsblatt oder im Bestätigungsstreifen „Neue Welt“.
- Forbidden: Abbrechen im Gründungsblatt ruft `gruendung_bestaetigen` nie auf; Identität (UI) erhält keine Referenz auf `KommandoPort`.
- Guardrail: Antwort auf einen Tipp innerhalb von 100 ms (GDD Game Feel; Messung in Story 009).

---

## Acceptance Criteria

- [ ] **AC-1 Öffnen (GDD AC-1).** Mit `RI-Daten` und leerem Speicher ist das Namensfeld leer, der Zähler „0 / 24“, genau ein Tupfen gewählt (`minze`), der Heimathafen-Text „Hamburg“, „Reederei gründen“ gesperrt und kein Hinweis da. Nach dem Antippen des Felds und einem Fokuswechsel ohne Eingabe steht „Gib deiner Reederei einen Namen.“.
- [ ] **AC-2 Ein Hinweis (GDD AC-5).** Mit dem Namen „---“ steht genau „Der Name braucht mindestens einen Buchstaben oder eine Ziffer.“, danach mit „südkreuz“ genau „So heißt schon eine andere Reederei.“; der Knopf ist in beiden Fällen gesperrt. Mit einem gültigen Namen ist er frei und kein Hinweis da.
- [ ] **AC-3 Tupfen und Parameter (Regel 5, 7).** Ein Tipp auf einen Tupfen wählt ihn, es ist immer genau einer gewählt, die Zeile zeigt „Hausfarbe: <Farbname>“. Der Tipp auf den freien Knopf liefert genau einmal die Gründungsparameter (`name_normalisiert` des Felds, Schlüssel, Heimathafen) und sperrt den Knopf mit „Wird gegründet …“; ein zweiter Tipp liefert nichts.
- [ ] **AC-4 Abbrechen sichtbar (GDD AC-19, Logikteil).** Im Fall „leer“ gibt es kein „Abbrechen“; in den Fällen „bestehende Welt nach neue Welt“ und „Laden gescheitert nach neue Welt“ gibt es „Abbrechen“, und Abbrechen verwirft die Eingabe, ohne Gründungsparameter zu liefern.

---

## Implementation Notes

- Klasse `src/anzeige/identitaet/gruendungsblatt_zustand.gd`, Eingabe als Wertobjekt (etwa `GruendungsblattDaten`: `name_max`, Liste der Hausfarben-Schlüssel mit Farbnamen und Hex, Heimathafen-Text, KI-Vergleichsformen, Fall mit oder ohne Abbrechen). Texte über Textschlüssel (`identitaet.titel` usw., Weltdaten Regel 7), nicht im Code.
- **Offener Punkt (nicht in dieser Story zu lösen):** Woher kommen diese Daten, solange keine Welt besteht? Die Lesesicht `identitaet_lesen()` ist dann leer, und die Presentation-Regel des Manifests erlaubt Hex-Werte nur über `identitaet_lesen().hausfarbe_hex`. Die Tupfen brauchen aber die Hex-Werte aller sieben Schlüssel vor der Gründung. Kein ADR legt diesen Weg fest. Diese Story bleibt davon frei, weil sie die Daten injiziert bekommt; der Weg ist der Blocker von Story 010.
- Die Doppeltipp-Sperre im Blatt ergänzt die Sperre im Host (`Host.gruendung_bestaetigen` liefert `false`, wenn schon eine Gründung vorgemerkt oder offen ist).

---

## Out of Scope

- Story 009: Szene, Layout, Bild und Bewegung.
- Story 010: Anschluss an `Host.gruendung_bestaetigen` und `Einstieg.gruendung_blatt_abgeglitten`.
- Story 011: Abbrechen-Wege mit den Plätzen.

---

## Files

- `src/anzeige/identitaet/gruendungsblatt_zustand.gd` (neu), `src/anzeige/identitaet/gruendungsblatt_daten.gd` (neu)
- `assets/data/darstellung/` (Texte des Blatts, Ort nach dem Muster `einstieg_texte.json`)
- `tests/unit/identitaet/gruendungsblatt_zustand_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/identitaet/gruendungsblatt_zustand_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/identitaet/story-007-namensformeln.md`
- Unlocks: Story 009, Story 010
