## Prüft, dass der Einstieg den Lauf nicht ändert (Einstieg Story 007, AC-2; GDD Einstieg Regel 6, AC-22 Querschnitt,
## ADR-0008 §5). Golden-Run-Variante: Ein Lauf von [GoldenRun] ohne Einstieg und einer mit lebendem Einstieg (Ladebildschirm
## in der Szene, Verteilung auf L1) enden bei jedem der drei festen Seeds mit demselben Ergebnis: Prüfsumme des
## Simulationszustands, Fehlerwert, Systemzähler, Spielzeit, Zahl der angenommenen Kommandos und Kommando-Log.
## Die Läufe gehen über 48 Spielstunden (`ZIEL_48H_S`); verglichen wird auch das Kommando-Log (`kommando_log`).
extends GdUnitTestSuite

const LADEBILDSCHIRM_SZENE: PackedScene = preload("res://src/anzeige/einstieg/ladebildschirm.tscn")
## 48 Spielstunden in Sekunden.
const ZIEL_48H_S: int = 48 * 3600
const LADEBILDSCHIRM_WERTE: String = "res://assets/data/darstellung/ladebildschirm.json"


## Quelle des Ladeergebnisses, das der Host dem Ladebildschirm weiterreicht.
class Quelle extends RefCounted:
	signal geladen(ergebnis: LadeErgebnis)


var _quelle: Quelle = null
var _bild: Ladebildschirm = null
var _einstieg: Einstieg = null


func after_test() -> void:
	if is_instance_valid(_bild):
		_bild.free()


# AC-2: der Einstieg ist wirklich verteilt (sonst bewiese der Vergleich nichts)
func test_der_einstieg_steht_auf_l1_karte() -> void:
	_einstieg_starten()

	assert_bool(_einstieg.ist_verteilt()).is_true()
	assert_int(_einstieg.bildschirm()).is_equal(Verteilung.Bildschirm.KARTE)


# AC-2: gleicher Lauf mit und ohne Einstieg, je Seed
func test_lauf_mit_einstieg_gleicht_dem_lauf_ohne_einstieg() -> void:
	for welt_seed: int in GoldenRun.seeds():
		var ohne: Dictionary = GoldenRun.lauf(welt_seed, ZIEL_48H_S)
		_einstieg_starten()
		var mit: Dictionary = GoldenRun.lauf(welt_seed, ZIEL_48H_S)

		assert_str(ohne["pruefsumme"] as String).is_not_empty()
		assert_dict(mit).is_equal(ohne)
		assert_int(ohne["angenommen"] as int).is_greater(0)
		assert_array(ohne["kommando_log"] as Array).is_not_empty()
		assert_int(ohne["spielzeit_s"] as int).is_greater_equal(ZIEL_48H_S)
		_bild.free()


func _einstieg_starten() -> void:
	_quelle = Quelle.new()
	var werte: LadebildschirmWerte = LadebildschirmWerte.aus_text(FileAccess.get_file_as_string(LADEBILDSCHIRM_WERTE))
	_bild = LADEBILDSCHIRM_SZENE.instantiate() as Ladebildschirm
	_bild.einrichten(werte)
	_bild.verdrahten(_quelle.geladen)
	add_child(_bild)
	_einstieg = Einstieg.new()
	_einstieg.ladebildschirm_verdrahten(_bild.beendet)
	var ergebnis: LadeErgebnis = LadeErgebnis.new()
	ergebnis.code = &"L1"
	_quelle.geladen.emit(ergebnis)
