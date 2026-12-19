# Story 002: Ladeprüfung des Abschnitts `identitaet`

> **Epic**: Reederei-Identität
> **Status**: Complete
> **Layer**: Core
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-16
> **Last Updated**: 2026-12-19 (umgesetzt, In Review)

## Context

**GDD**: `design/gdd/reederei-identitaet.md` (Edge Cases „Laden und Versionen“; AC-11)
**Requirement**: `TR-identitaet-008`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Ein geladener Platz ohne Abschnitt `identitaet` lässt das Laden scheitern; für `identitaet` gibt es keine Migration und keinen Startzustand beim Laden. Ein leerer Name oder ein Name mit mehr als 32 Codepunkten (Obergrenze der Spanne von `name_max`) gilt als beschädigt. Die Prüfung ist bewusst lockerer als beim Gründen: Ein Name über einem später gesenkten `name_max` oder gleich einem später geänderten `ki_name` lädt.

**ADR Governing Implementation**: ADR-0005 §2 (`abschnitt_lesen` auf einer Kopie, `false` lässt das ganze Laden scheitern); ADR-0002 §8, §9 Schritt 5 (Abschnitt fehlt ohne vorgesehenen Startzustand: `MIGRATION_GESCHEITERT`)
**ADR Decision Summary**: Jeder Abschnitt liest auf einer Kopie und liefert bei Scheitern `false`; die Ladefolge bricht dann ab. Ein fehlender Abschnitt ohne vorgesehenen Startzustand endet in Schritt 5 als „Migration gescheitert“.
**ADR Version**: 2026-12-11 (ADR-0005); 2026-12-16 (ADR-0002)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Die Länge zählt Codepunkte nach NFC (GDD Formel `laenge`, ADR-0011 Entscheidung 1) über `UnicodeNamen.laenge(name, tabellen)`; Import und Umzug können zerlegte Namen liefern, ein Rohtext-`String.length()` genügt nicht. Die Tabellen kommen per DI (dritter Parameter von `Identitaet._init`) oder aus den Standardtabellen. Jede Überschreibung mit typisierter Rückgabe hat in allen Pfaden ein explizites `return` (4.7).

**Control Manifest Rules (Core)**:
- Required: `abschnitt_lesen` läuft auf einer Kopie, migriert Version für Version und gibt bei Scheitern `false` zurück; ein scheiternder Abschnitt lässt das ganze Laden scheitern.
- Forbidden: keine stille Reparatur eines beschädigten Abschnitts (kein Vorgabename).
- Guardrail: keiner über die Ladefolge hinaus.

---

## Acceptance Criteria

*Aus GDD AC-11 und Edge Cases „Laden und Versionen“:*

- [x] **AC-1 Abschnitt fehlt.** Ein Platz im Fake-Speicher ohne Abschnitt `identitaet` endet beim Laden mit `MIGRATION_GESCHEITERT` (Schritt 5); `identitaet` meldet keinen vorgesehenen Startzustand für das Laden.
- [x] **AC-2 Name beschädigt.** `abschnitt_lesen` liefert `false` für einen leeren Namen und für einen Namen mit 33 Codepunkten; der Zustand des Systems bleibt unverändert, und das Laden scheitert.
- [x] **AC-3 Locker beim Laden.** Ein Name mit 30 Codepunkten (über `name_max` 24) lädt; ebenso ein Name, der einem `ki_name` gleicht. Die Lesesicht liefert ihn danach unverändert.

---

## Implementation Notes

- Prüfung in `Identitaet.abschnitt_lesen` nach dem Lesen der drei Felder, vor dem Übernehmen: leerer Name oder Länge über `NAME_LAENGE_LADEN_MAX` (32) liefert `false`, der Zustand bleibt. Die Länge ist `UnicodeNamen.laenge(name, tabellen)`, also Codepunkte nach NFC; eine Länge unter 0 (keine Tabellen) lehnt ab. Der Name bleibt wie gespeichert (zerlegt bleibt zerlegt).
- Review-Fix: vorher `String.length()` auf dem Rohtext. Test: 32 mal „a“+U+0308 lädt unverändert, 33 mal scheitert. Rot-Probe: zurück auf `String.length()` gestellt, der 32-Fall schlug fehl; wiederhergestellt grün.
- Neue Tests nach Review: Pipeline mit gültigem Abschnitt (Status GEWAEHLT, Lesesicht-Name), Typen (StringName, int), Determinismus, Version 0 und 2, fehlende, überzählige und falsch getypte Felder, Anker `NAME_LAENGE_LADEN_MAX == 32`, leere Hausfarbe und unbekannter Heimathafen werden angenommen (GDD „Laden und Versionen“, im Kommentar von `abschnitt_lesen` festgehalten), ohne Tabellen lehnt das Laden ab. Pipeline-Tests liegen jetzt in `tests/integration/identitaet/`.
- AC-1 brauchte keine Änderung am Spielstand: `startzustand_vorgesehen` liefert standardmäßig `false`, `HostLaden.ModulAbschnitt` überschreibt es nicht; Platz ohne `identitaet` endet mit `MIGRATION_GESCHEITERT`, Schlüssel `identitaet`.
- OFFEN (Host): `HostSysteme.bauen` baut `Identitaet` ohne Tabellen, und der Host ruft `UnicodeNamen.laden` noch nicht auf. Ohne Standardtabellen lehnt das Laden jeden Abschnitt ab. Folge heute: `simulationskern_laden_fenster_echt_test` und `simulationskern_determinismus_echter_kern_test` sind rot (mit der alten `length()`-Prüfung grün). Behebung gehört in den Host (Tabellen laden, an `Identitaet.new` geben oder `UnicodeNamen.standard_setzen`), nicht in dieses System.

Abschluss (Koordinator, 2026-12-19): Review-Fixes eingearbeitet; gemeinsam mit identitaet/003, 005, 007 und prognose/002 und 009 geschlossen. Nachlauf Koordinator: volle Suite über den Arbeitsbaum grün (3893 Tests, 0 Fehler). Status Complete.
