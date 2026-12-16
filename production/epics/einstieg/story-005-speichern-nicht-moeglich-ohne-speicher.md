# Story 005: Speichern nicht möglich (L10) und Zustand Ohne Speicher

> **Epic**: Einstieg
> **Status**: Ready
> **Layer**: Presentation
> **Type**: Integration
> **Estimate**: M (etwa 1 Tag)
> **Manifest Version**: 2026-12-16
> **Last Updated**: 2026-12-16 (angelegt durch producer, S21-A1, `/create-stories einstieg`)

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

- [ ] **AC-1 Ablauf.** Meldet der Spielstand L10 (Fake-Adapter ohne Datenbank, ebenso mit zweimal gescheitertem Beanspruchen), steht das Sheet „Speichern nicht möglich“; nach dem Schließen steht das Gründungsblatt (Platzhalter, solange Reederei-Identität kein Blatt hat). Beide Ursachen zeigen denselben Bildschirm.
- [ ] **AC-2 Ohne Speicher.** Nach der Bestätigung der Gründung über `Host.gruendung_bestaetigen` geht der Kern nach Live, der Einstieg in den Zustand „Ohne Speicher“ (Karte-Platzhalter mit Hinweisband), und der Fake-Adapter erhält bis zum Ende des Tests keinen Schreibaufruf. Ein Spielerkommando wird mit `nicht_gesichert` abgelehnt.
- [ ] **AC-3 Kein zweiter Weg.** Im Zustand „Ohne Speicher“ öffnet kein Bedienelement des Einstiegs das Gründungsblatt erneut; erst ein Neuladen setzt den Zustand zurück.

---

## Implementation Notes

- Den Schreibschutz trägt der Spielstand (ADR-0002 §17); der Einstieg prüft ihn nur im Test über den Fake-Adapter, er baut keinen eigenen.
- Hinweisband und Sheet sind Platzhalter mit festem Text aus den Texttabellen; ihr Aussehen kommt mit der Entscheidungs-Oberfläche.

---

## Out of Scope

- Schreibfehler nach einer Gründung mit Speicher (GDD Regel 4, Story 010)
- Gründungsblatt selbst (Epic Reederei-Identität)

---

## Files

- `src/anzeige/einstieg/einstieg.gd` (Zustand Ohne Speicher)
- `tests/integration/einstieg/einstieg_ohne_speicher_test.gd` (neu)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/einstieg/einstieg_ohne_speicher_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Dependencies

- Depends on: `production/epics/einstieg/story-004-verteilung-l1-bis-l10.md`
- Wartet auf (ohne Story, nicht blockierend): Gründungsblatt aus Reederei-Identität; bis dahin Platzhalter
- Unlocks: Story 010
