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
var _wanduhr: Callable = Callable()
var _neue_welt_besuch: Callable = Callable()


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


## Wert des ersten Platzes einer neuen Welt (Edge Case „neue Welt“): die Messung reist mit allen Sätzen, Start und
## `person` mit; im Kopf kommt ein Weltwechsel (Wanduhr, Position Besuche, Position Eingriffe) dazu, höchstens
## `weltwechsel_max`, darüber steigt `weltwechsel_verworfen`. `letzte_id` wird 0, weil die neue Welt ihre Eingriffs-IDs
## neu zählt. Im Zustand Aus bytegleich (Regel 2). Ändert keinen Zustand der Quelle; die Gründung lädt den Wert.
func neue_welt_wert() -> Variant:
	if not _aktiv:
		return _roh.duplicate()
	var s: MessungStand = MessungStand.dekodieren(_roh)
	if s.weltwechsel.size() < _grenzen.weltwechsel_max:
		var uhr: int = int(_wanduhr.call()) if _wanduhr.is_valid() else 0
		s.weltwechsel.append(MessungStand.Weltwechsel.new(uhr, s.besuche_anzahl(), s.eingriffe_anzahl()))
	else:
		s.weltwechsel_verworfen += 1
	s.letzte_id = 0
	if _neue_welt_besuch.is_valid():
		_neue_welt_besuch.call(s)
	return s.kodieren()


## Setzt den Besuchssatz der neuen Welt (`func(s: MessungStand) -> void`, ADR-0002 §15, Nachtrag 2026-12-22): Er hängt in
## [method neue_welt_wert] nach dem Weltwechsel einen Satz an die Kopie; die Werte liefert der Host. Ohne Callable kein Satz.
func neue_welt_besuch_setzen(besuch: Callable) -> void:
	_neue_welt_besuch = besuch


## Setzt die Wanduhr des Hosts (`func() -> int`, UTC-Sekunden) für den Weltwechsel.
func wanduhr_setzen(wanduhr: Callable) -> void:
	_wanduhr = wanduhr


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
