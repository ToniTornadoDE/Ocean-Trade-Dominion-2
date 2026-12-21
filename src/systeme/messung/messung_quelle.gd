## Quelle des Spielstand-Abschnitts `messung` (GDD `test-messung.md` Regeln 8 und 13; ADR-0002 §15; ADR-0005 §7).
##
## Die Test-Messung ist kein Fachsystem: Sie meldet keinen Abschnitt beim Kern an. Der Spielstand zieht
## [method wert_lesen] am Ereignisrand; der Wert liegt außerhalb der Prüfsumme des Simulationszustands, aber in der
## Datenprüfsumme des Platzes. Die Quelle hält den geladenen Block roh und gibt ihn unverändert zurück, solange sich
## nichts ändert. Eine höhere Abschnittsversion lehnt schon die Ladepipeline ab („Bitte aktualisieren“,
## [AbschnittMigration]).
class_name MessungQuelle
extends EigenabschnittQuelle

## Schlüssel des Abschnitts im Platz.
const SCHLUESSEL: StringName = &"messung"
## Aktuelle Version des Abschnitts.
const VERSION: int = 1

var _grenzen: MessungGrenzen = null
var _aktiv: bool = true
var _roh: PackedByteArray = PackedByteArray()


## Neue Quelle mit leerer Messung; [param grenzen] und [param aktiv] (`messung_aktiv`) kommen aus der Klasse B.
func _init(grenzen: MessungGrenzen, aktiv: bool = true) -> void:
	_grenzen = grenzen
	_aktiv = aktiv
	_roh = MessungStand.new().kodieren()


## `&"messung"`.
func schluessel() -> StringName:
	return SCHLUESSEL


## Version des Abschnitts im Build: 1.
func version() -> int:
	return VERSION


## Der aktuelle Block; eine Kopie.
func wert_lesen() -> Variant:
	return _roh.duplicate()


## Version 1 ist die erste; es gibt keinen Schritt davor. `null` heißt Scheitern.
func migrieren(_von_version: int, _wert: Variant) -> Variant:
	return null


## Die leere Messung (Platz ohne Abschnitt `messung`).
func leer() -> Variant:
	return MessungStand.new().kodieren()


## Wert des ersten Platzes einer neuen Welt: die Messung reist mit (Edge Case „neue Welt“). Ändert keinen Zustand.
func neue_welt_wert() -> Variant:
	return _roh.duplicate()


## Übernimmt den geprüften Wert und ersetzt die Messung ganz. Ein Wert, der kein gültiger Block ist, gilt als leer.
func laden(wert: Variant) -> void:
	var block: PackedByteArray = wert if wert is PackedByteArray else PackedByteArray()
	if MessungStand.dekodieren(block) == null:
		block = leer() as PackedByteArray
	_roh = block.duplicate()


## Kopie des gehaltenen Stands.
func stand() -> MessungStand:
	return MessungStand.dekodieren(_roh)


## Die Grenzen aus der Klasse B.
func grenzen() -> MessungGrenzen:
	return _grenzen


## true im Zustand Läuft oder Voll; false im Zustand Aus (`messung_aktiv` = false, Regel 2).
func aktiv() -> bool:
	return _aktiv


## Ändert die Messung über [param aenderung] (`func(stand: MessungStand) -> void`) an einer Kopie und übernimmt sie.
## Im Zustand Aus geschieht nichts, und der Block bleibt bytegleich (Regel 2); dann false.
func aendern(aenderung: Callable) -> bool:
	if not _aktiv:
		return false
	var s: MessungStand = MessungStand.dekodieren(_roh)
	aenderung.call(s)
	_roh = s.kodieren()
	return true
