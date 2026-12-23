## Zahl der Aufbauten der Schiffe-Sicht je Snapshot der Darstellung (Wirtschaft Regel 13, ADR-0005 §3): Die Lesesicht der
## Wirtschaft liest die Schiffe für Flotte und Kreditrahmen aller Konten einmal, die der Fracht das Liniennetz nur nach
## einer Änderung der Linien.
extends GdUnitTestSuite

const SCHIFFE: StringName = &"schiffe"
const SPIELER: int = 1
const KI: int = 2


## Register über den Modulen des echten Kerns, das die Aufbauten je Schlüssel zählt.
class ZaehlRegister extends LesesichtRegister:
	var aufbauten: Dictionary[StringName, int] = {}

	func sicht(schluessel: StringName) -> Lesesicht:
		var s: Lesesicht = super.sicht(schluessel)
		if s != null:
			aufbauten[schluessel] = aufbauten.get(schluessel, 0) + 1
		return s


var _aufbau: EchterKernAufbau = null
var _register: ZaehlRegister = null


func before_test() -> void:
	_aufbau = EchterKernAufbau.bauen()
	assert_bool(_aufbau.gruenden()).is_true()
	assert_array(_aufbau.startfehler).is_empty()
	_register = ZaehlRegister.new(_aufbau.kern._spielzeit, _aufbau.kern._geordnet)
	_aufbau.kern.ableiten(_register)
	_register.aufbauten.clear()


func _wirtschaft() -> Wirtschaft:
	return _aufbau.system(&"wirtschaft") as Wirtschaft


func test_die_sicht_der_wirtschaft_baut_die_schiffe_einmal_fuer_alle_konten() -> void:
	assert_int(_wirtschaft().konten.size()).is_equal(2)
	assert_object(_register.sicht(&"wirtschaft")).is_not_null()
	assert_int(_register.aufbauten.get(SCHIFFE, 0)).is_equal(1)


## Je eine für die Karte, für `schiffe_zugeteilt` des Liniennetzes und für die Wirtschaft.
func test_ein_snapshot_der_darstellung_baut_die_schiffe_dreimal() -> void:
	var port: KernLesesichtPort = KernLesesichtPort.new(_aufbau.kern, _register, Host.sichten_der_darstellung())
	assert_object(port.snapshot().sicht(SCHIFFE)).is_not_null()
	assert_int(_register.aufbauten.get(SCHIFFE, 0)).is_equal(3)


## Kein Wert überdauert den Aufruf: Ein neues Schiff steht in der nächsten Sicht derselben Sekunde.
func test_ein_neues_schiff_steht_in_der_naechsten_sicht() -> void:
	var vorher: WirtschaftLesesicht = _wirtschaft().lesesicht_aufbauen(SPIELER)
	_aufbau.bestuecken()
	var nachher: WirtschaftLesesicht = _wirtschaft().lesesicht_aufbauen(SPIELER)
	assert_int(nachher.gueltig_ab_s).is_equal(vorher.gueltig_ab_s)
	assert_dict(nachher.flotte).is_not_equal(vorher.flotte)
	assert_int(nachher.rahmen).is_greater(vorher.rahmen)
	assert_int(nachher.rahmen_von(SPIELER)).is_equal(nachher.rahmen)
	assert_int(nachher.rahmen_von(KI)).is_equal(vorher.rahmen_von(KI))
