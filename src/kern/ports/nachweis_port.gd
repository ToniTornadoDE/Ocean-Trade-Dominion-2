## Einziger Weg des Kerns zum Nachweis (ADR-0001 Entscheidung 3).
##
## Vom Nachweis implementiert, vom Host bzw. Testgerüst vor dem Laden mit
## Kern.nachweis_anmelden() angemeldet, höchstens einmal. Nur der Hauptverlauf und
## der Planer des Kerns rufen ihn, nie ein Fork. Kein Aufruf ändert Simulationszustand
## oder Prüfsumme.
@abstract
class_name NachweisPort
extends RefCounted


## Liefert das kleinste feststehende t_ende eines offenen Fensters ohne gesicherten Hauptwert; -1, wenn keines.
@abstract func naechste_grenze_s() -> int

## Meldet das Fensterende. Form (a): [param vor_log_index] = -1, vor dem ersten Ereignis
## bzw. Vorrücken nach t_ende. Form (b): Log-Index des ersten Eingriffs eines Besuchs,
## vor dessen Wirkung. Sichert den Hauptwert genau einmal je Fenster; sonst ohne Wirkung.
@abstract func fensterende_erreicht(t_ende: int, vor_log_index: int, sichten: LesesichtRegister) -> void

## Meldet die bestätigte Zielzeit eines Öffnens, das ein Fenster beendet. Wirkt nur auf ein
## offenes Fenster mit t_z < t_ziel ohne festes t_ende.
@abstract func zielzeit_bestaetigt(t_ziel: int) -> void

## Meldet einen angelegten Zwischenstand vor jedem ersten Eingriff eines Besuchs,
## auch ohne offenes Fenster und bei der Wiedergabe.
@abstract func zwischenstand_angelegt(t_z: int, eingriff_log_index: int, sichten: LesesichtRegister) -> void

## Meldet ein angenommenes Spielerkommando nach seiner Wirkung (Live und Wiedergabe).
## Liefert neue oder geänderte Kontrollaufträge des Fensters; leer, wenn keine.
@abstract func kommando_angenommen(kommando: Kommando, log_index: int, zeit: int, wirkung: Wirkung) -> Array[KontrollAuftrag]

## Meldet den Halt eines Kontrollverlaufs. [param ohne_eingriff]: Eingriffs-ID des
## weggelassenen Eingriffs, 0 für den Verlauf ohne alle.
@abstract func kontrolle_am_halt(t_z: int, ohne_eingriff: int, t_ende: int, sichten: LesesichtRegister) -> void

## Meldet, dass ein Auftrag endgültig ohne Wert endet. [param grund]:
## &"zwischenstand_fehlt", &"versuche_erschoepft" oder &"regeldaten_geaendert".
@abstract func kontrolle_nicht_ermittelt(t_z: int, ohne_eingriff: int, grund: StringName) -> void

## Setzt die Fensterdaten nach dem Laden bzw. verwirft sie nach der Gründung (null).
@abstract func zuruecksetzen(fensterdaten: Variant) -> void

## Liefert die Fensterdaten als Wertbaum; ändert nichts. Festes Format für den Kern (Story 054, AC-B15):
## ein Dictionary; der Schlüssel `auftraege` ist eine Liste von Paaren [code][t_z, eingriff_id][/code] der
## Aufträge, die der Nachweis noch offen führt. Weitere Schlüssel gehören dem Nachweis; der Kern liest nur
## `auftraege`. Nach dem Laden endet jeder dieser Aufträge mit [method kontrolle_nicht_ermittelt]
## (`zwischenstand_fehlt`), weil kein Zwischenstand den Neustart überlebt.
@abstract func fensterdaten_lesen() -> Variant
