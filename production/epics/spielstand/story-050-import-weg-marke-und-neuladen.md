# Story 050: Import-Weg im Produkt, Marke `import_geladen` und Neuladen nach dem Ersetzen

> **Epic**: Spielstand
> **Status**: In Review
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: M (etwa 1 Tag)
> **Manifest Version**: 2026-12-19 (der Nachtrag ADR-0002 §19 vom 2026-12-22 ist jünger als dieses Manifest; die Regeln unten stammen deshalb direkt aus der ADR)
> **Last Updated**: 2026-12-23

## Context

**GDD**: `design/gdd/spielstand.md` (Regeln 15 bis 17, Edge Cases „Ersetzen bricht nach dem ersten Platz ab“, AC-31 bis AC-33), `design/gdd/test-messung.md` (Regel 3, AC-27)
**Requirement**: `TR-spielstand-???` (kein Eintrag für den Import-Weg im Produkt; Spielstand Regeln 16 und 17)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Bisher baut außerhalb von `src/spielstand/` kein Produktionscode `SpielstandErsetzen`, und `SpielstandExport.importieren_pruefen` ruft dort niemand auf. Nur Tests bauen den Import von Hand. Das Signal `neu_laden_angefordert` verbindet der Host nicht, und der Lauf nach dem Neuladen weiß nicht, dass er einen Import lädt. Diese Story schließt alle drei Lücken nach ADR-0002 §19.

**ADR Governing Implementation**: ADR-0002: Spielstand und Speicher-Port (§19 Nachtrag 2026-12-22; §9 Schritte 2 und 3, §13, §18); ADR-0009 §5 (Klarstellung 2026-12-22)
**ADR Decision Summary**: Die Journal-Transaktion des Ersetzens schreibt im Store `journal` die Marke `import_geladen` (Generation, 8 Byte Big Endian). Das Beanspruchen liest und löscht sie und liefert dann 24 Byte (Generation, `ersetzen_offen` oder −1, `import_geladen`). Bei L1 setzt der Spielstand `LadeErgebnis.import_geladen`, wenn der gewählte Platz die Generation der Marke trägt. Der Host bietet Prüfen und Ersetzen eines Importblocks an und verbindet `neu_laden_angefordert` mit einer Neulade-Callable seiner Eingaben, im Web `location.reload()`.
**ADR Version**: 2026-12-22 (Nachtrag ADR-0002 §19)

**Engine**: Godot 4.7.2 | **Risk**: MEDIUM
**Engine Notes**: IndexedDB über die JavaScript-Brücke im Web-Build; headless mit `FakeAdapter`. Das Neuladen im Web läuft über `JavaScriptBridge` nur im Host.

**Control Manifest Rules (Foundation, aus ADR-0002 §19 bis zur Erneuerung des Manifests)**:
- Required: Die Marke `import_geladen` entsteht nur in der einen Journal-Transaktion des Ersetzens; es kommt keine Transaktion dazu.
- Required: Das Neuladen geht nur vom Host aus, über die Neulade-Callable; kein anderer Knoten ruft `JavaScriptBridge`.
- Forbidden: Den Import aus Generation, Sicherungszeit oder Inhalt ableiten.

---

## Acceptance Criteria

- [x] **AC-1 Marke schreiben.** GIVEN ein geprüfter Importblock mit und einer ohne Journal-Einträge, WHEN das Ersetzen gelingt, THEN steht im Store `journal` unter `import_geladen` die Generation des Ersetzens, und `ersetzen_offen` fehlt. Scheitert die Journal-Transaktion, fehlt `import_geladen`.
- [x] **AC-2 Marke lesen.** GIVEN die Marke im Store `journal`, WHEN das nächste Laden beansprucht, THEN ist die Marke danach gelöscht, und `LadeErgebnis.import_geladen` ist bei L1 true, wenn der gewählte Platz ihre Generation trägt, sonst false. Ein zweites Laden liefert false.
- [x] **AC-3 Verträglichkeit.** Ohne `import_geladen` liefert das Beanspruchen 8 oder 16 Byte wie bisher, und `eintraege_fehlen` verhält sich unverändert (bestehende Tests zu AC-32 bleiben grün). Mit beiden Marken liefert es 24 Byte, und beide Merkmale stimmen.
- [x] **AC-4 Neuladen.** GIVEN ein Host mit einer Neulade-Callable, WHEN ein Import über den Host ersetzt wird, THEN ruft der Host die Callable nach `ersetzt` mit `ok` genau einmal und ebenso nach dem Scheitern nach dem ersten Platz; beim Scheitern im Beanspruchen oder im ersten Platz und bei `woanders_geoeffnet` ruft er sie nicht.
- [x] **AC-5 Import-Weg.** Der Host prüft einen Importblock mit den Systemen und Quellen des laufenden Spiels (`importieren_pruefen`) und ersetzt mit der Prüfung über den Speicher-Adapter des laufenden Spiels. Ein neuer Host auf demselben Speicher lädt danach den Platz des Blocks (L1) mit `import_geladen` true.
- [x] **AC-6 IndexedDB.** `idb_bruecke.js` schreibt die Marke in `journal_ersetzen` mit und liest und löscht sie im Beanspruchen mit derselben Semantik wie der Fake. Beleg im Web-Testbau mit Playwright, soweit ohne Gerät möglich; am iPhone „nicht gemessen“.

---

## Implementation Notes

- Die Marke kann als Text-Paar in `journal_ersetzen` mitgehen; die Brücke legt Schlüssel, die nicht 16 Byte lang sind, als UTF-8-Text ab.
- `LadePipeline.Ergebnis` bekommt `import_generation` neben `marke_generation`; `Spielstand.lade_ergebnis_bauen` setzt `LadeErgebnis.import_geladen` wie `eintraege_fehlen`.
- Die Neulade-Callable ist ein Feld der Host-Eingaben; im Web baut der Host sie mit `JavaScriptBridge.eval("location.reload()")`, headless bleibt sie leer oder ein Fake.
- Die Knöpfe im Import-Sheet der Oberfläche gehören nicht zu dieser Story.

---

## Out of Scope

- Anbindung des Import-Sheets und des Menüs Spielstand an die Host-Aufrufe (Oberfläche).
- messung/007 AC-27 Teile 2 und 3 (nutzen das Merkmal über `HostMessung.import_geladen()`).
- GDD-Satz zu Regel 16 und 17 (an `game-designer` gemeldet).

---

## Files

- `src/spielstand/ersetzen.gd`, `src/spielstand/lade_pipeline.gd`, `src/spielstand/spielstand.gd`, `src/spielstand/adapter/adapter_format.gd`, `src/spielstand/adapter/fake_adapter.gd`, `src/spielstand/adapter/idb_bruecke.js`, `src/kern/ports/lade_ergebnis.gd`, `src/host/host.gd`
- `tests/integration/spielstand/spielstand_import_marke_test.gd`, `tests/integration/host/host_import_neuladen_test.gd`

---

## Dependencies

- `production/epics/spielstand/story-019-ersetzen-ablauf.md` und `production/epics/spielstand/story-020-ersetzen-scheitert.md` (Complete)
- Blocks: `production/epics/messung/story-007-besuchsausloeser-und-sicherung.md` (AC-27 Teile 2 und 3)

---

## Completion Notes (Stand 2026-12-22)

- AC-1 bis AC-3 in 0dadcb7a: Marke im Fake und in `idb_bruecke.js`, `LadePipeline.Ergebnis.import_geladen()`, `LadeErgebnis.import_geladen` (Datei liegt unter `src/kern/lade_ergebnis.gd`, nicht `src/kern/ports/`). Der Adapter schreibt die Marke selbst mit der Generation von `journal_ersetzen`; keine neue Adapter-Signatur. Test `spielstand_import_marke_test.gd` (10 Fälle), vorher rot (Parse: Konstante fehlt). Läufe: unit/spielstand 340, integration/spielstand 279 grün.
- AC-4 und AC-5 ohne `host.gd` in 700abc4b: `src/host/host_import.gd` (Prüfen, Ersetzen, Neulade-Callable genau einmal) mit `host_import_neuladen_test.gd` (8 Fälle, inklusive neuer Ladepipeline auf demselben Speicher mit L1 und `import_geladen`). Gegenprobe rot mit stillgelegter Callable.
- Host verdrahtet: `Host.Eingaben.neu_laden` (Web ohne eigene Callable: `location.reload()` über `JavaScriptBridge`), `Host.Ergebnis.import`, `Host.import_pruefen` und `Host.import_ersetzen`; `HostLaden.fachabschnitte()` und `quellen()` liefern die Ports fürs Prüfen. Bei L1 mit `import_geladen` ruft der Host `HostMessung.import_geladen()`. Beleg über den Produktionsstart: `tests/integration/messung/messung_import_ausloeser_test.gd` (Import über den Host auf leerem Speicher, Neulade-Callable genau einmal, neuer Host lädt L1). Gegenprobe rot ohne den L1-Aufruf. Läufe: unit/host 208, integration/host 210, unit/messung 104, integration/messung 11 grün.
- AC-6 belegt im Web-Testbau (Chrome 159, Playwright): Prüfung `import_marke` in `tests/web/idb_adapter_smoke.gd`, 10 Schritte, IndexedDB und Fake antworten gleich. Beleg: `production/qa/evidence/spielstand-050-import-marke.md`. iPhone nicht gemessen.
- Hinweis: Produktiv merkt bisher niemand den lokalen Stand in einem `SpielstandExport`. Der Vergleich in `pruefen` läuft deshalb gegen einen leeren Stand. Der Export-Weg im Host ist nicht Teil dieser Story.
- Nachtrag 2026-12-22: Der Hinweis zum leeren Vergleichsstand gilt nicht mehr. `HostMerkAdapter` merkt den lokalen Stand, `HostImport` vergleicht dagegen (40a8d1d5, im Host angeschlossen mit `host_spielstand_anschluss.gd`).

- Nachprüfung 2026-12-23: `tests/unit` und `tests/integration` von spielstand, simulationskern und host liefen zusammen grün (2375 Fälle mit karte-Integration und zwei Einzelsuiten; 5 Prüfungen der Build-Kennung brauchen ein Git-Repository und liefen einzeln grün). Status „In Review“; iPhone nicht gemessen.
