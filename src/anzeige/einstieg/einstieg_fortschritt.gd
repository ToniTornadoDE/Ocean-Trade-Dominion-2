## Fortschritt des Einstiegs als eigener Abschnitt `einstieg` (einstieg/002, GDD Einstieg Regel 12, ADR-0002 §15).
##
## Der Abschnitt gehört weder dem Kern noch einem Fachsystem. Der Spielstand zieht den Wert über
## [method wert_lesen], wenn er einen Platz baut, und gibt ihn über [method laden] zurück, aber erst nach
## gelungenem Laden. Der Wertbaum (ADR-0002 §7) kennt kein bool: Die Werte stehen als Ganzzahl 0 oder 1 in einer
## Tabelle mit den Textschlüsseln `teil1_fertig` und `teil2_fertig`. Der Abschnitt zählt nicht zur Prüfsumme des
## Simulationszustands, wohl aber zur Datenprüfsumme des Platzes. Version 1; es gibt noch keine Migration.
class_name EinstiegFortschritt
extends EigenabschnittQuelle

## Schlüssel des Abschnitts im Platz.
const SCHLUESSEL: StringName = &"einstieg"
## Aktuelle Version des Abschnitts.
const VERSION: int = 1
## Tabellenschlüssel von Teil 1.
const FELD_TEIL1: String = "teil1_fertig"
## Tabellenschlüssel von Teil 2.
const FELD_TEIL2: String = "teil2_fertig"

var _teil1_fertig: bool = false
var _teil2_fertig: bool = false


## Teil 1 ist beendet (gesetzt durch „Los geht’s“ oder „Überspringen“).
func teil1_fertig() -> bool:
	return _teil1_fertig


## Teil 2 ist beendet.
func teil2_fertig() -> bool:
	return _teil2_fertig


## Setzt `teil1_fertig` sofort im Speicher; gesichert wird es mit dem nächsten Platz (Regel 12).
func teil1_setzen(fertig: bool) -> void:
	_teil1_fertig = fertig


## Setzt `teil2_fertig` sofort im Speicher.
func teil2_setzen(fertig: bool) -> void:
	_teil2_fertig = fertig


## Schlüssel des Abschnitts: `&"einstieg"`.
func schluessel() -> StringName:
	return SCHLUESSEL


## Version des Abschnitts im Build: 1.
func version() -> int:
	return VERSION


## Der aktuelle Wert als Wertbaum (Tabelle, Ganzzahlen 0 oder 1).
func wert_lesen() -> Variant:
	return _wert(_teil1_fertig, _teil2_fertig)


## Version 1 ist die erste; es gibt keinen Schritt davor. `null` heißt Scheitern.
func migrieren(_von_version: int, _wert_alt: Variant) -> Variant:
	return null


## Der Wert eines Platzes ohne Abschnitt: false, false (Regel 12, Edge Case `teil1_fertig` false).
func leer() -> Variant:
	return _wert(false, false)


## Der Wert des ersten Platzes einer neuen Welt: der aktuelle Stand unverändert (Regel 12, ADR-0002 §15).
func neue_welt_wert() -> Variant:
	return _wert(_teil1_fertig, _teil2_fertig)


## Übernimmt den geprüften Wert. Ein fehlender oder kein-Ganzzahl-Eintrag gilt als false.
func laden(wert: Variant) -> void:
	var tabelle: Dictionary = wert if wert is Dictionary else {}
	_teil1_fertig = _gesetzt(tabelle, FELD_TEIL1)
	_teil2_fertig = _gesetzt(tabelle, FELD_TEIL2)


static func _wert(teil1: bool, teil2: bool) -> Dictionary:
	return {FELD_TEIL1: 1 if teil1 else 0, FELD_TEIL2: 1 if teil2 else 0}


static func _gesetzt(tabelle: Dictionary, feld: String) -> bool:
	var eintrag: Variant = tabelle.get(feld, 0)
	return eintrag is int and (eintrag as int) != 0
