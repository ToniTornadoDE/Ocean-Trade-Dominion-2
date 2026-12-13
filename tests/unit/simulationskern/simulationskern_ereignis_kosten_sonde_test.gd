## Prüft die Kostensonde des Messbaus (Story 047, ADR-0005 §11 und §12, ADR-0008 §7).
## `c_max_us` und die Messschwelle liest der Test aus `kern_regeln.json` (Klasse B, als Text).
extends GdUnitTestSuite

const FIXTURE: String = "res://tests/fixtures/simulationskern/kern_regeln.json"
const ART_A: StringName = &"kosten_a"
const ART_B: StringName = &"kosten_b"
const PHASE: int = 40

var _scheibe: FakeScheibe


## Fachsystem mit zwei Ereignisarten; jedes Ereignis kostet auf der FakeScheibe den Betrag aus
## `kosten` (je Art, in Aufrufreihenfolge).
class KostenSystem extends TestSystemBasis:
	var scheibe: FakeScheibe
	var kosten: Dictionary = {}
	var _gelaufen: Dictionary = {}

	func ereignisarten() -> Array[StringName]:
		return [ART_A, ART_B]

	func ereignis_behandeln(ereignis: Ereignis) -> void:
		var index: int = _gelaufen.get(ereignis.art, 0)
		_gelaufen[ereignis.art] = index + 1
		scheibe.ereignis_melden((kosten[ereignis.art] as Array)[index])


func before_test() -> void:
	# Kein Zuwachs je Aufruf: Kosten sind genau die gemeldeten Beträge.
	_scheibe = FakeScheibe.new(8667, 0, 1)


func _klasse_b(schluessel: String) -> int:
	var daten: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(FIXTURE))
	var gelesen: GanzzahlErgebnis = Ganzzahl.lesen(daten["klasse_b"][schluessel])
	assert_bool(gelesen.ok).is_true()
	return gelesen.wert


func _sonde(messbau: bool) -> EreignisKostenSonde:
	var einstellungen: KernEinstellungen = KernEinstellungen.new()
	einstellungen.messbau = messbau
	einstellungen.einfrieren()
	return EreignisKostenSonde.new(einstellungen, _scheibe, _klasse_b("messschwelle_us"),
			_klasse_b("c_max_us"))


func _lauf(sonde: EreignisKostenSonde, kosten_a: Array[int], kosten_b: Array[int]) -> EreignisLauf:
	var system: KostenSystem = KostenSystem.new(&"kosten")
	system.scheibe = _scheibe
	system.kosten = {ART_A: kosten_a, ART_B: kosten_b}
	var systeme: Array[Fachsystem] = [system]
	var lauf: EreignisLauf = EreignisLauf.new(EreignisWarteschlange.new(), Spielzeit.new(0),
			Fehlerzaehler.new(), systeme, 100)
	lauf.sonde_setzen(sonde)
	var nummer: int = 0
	for art: StringName in [ART_A, ART_B]:
		for i: int in (system.kosten[art] as Array).size():
			var ereignis: Ereignis = Ereignis.new()
			ereignis.zeit = 1 + i
			ereignis.art = art
			ereignis.nummer = nummer
			nummer += 1
			assert_bool(lauf.ereignis_planen(ereignis, PHASE)).is_true()
	return lauf


# --- AC-1 ---

func test_ac1_je_art_anzahl_summe_maximum() -> void:
	var sonde: EreignisKostenSonde = _sonde(true)
	_lauf(sonde, [10, 30, 20], [5, 7]).bis(10)
	assert_array(sonde.arten()).contains_exactly([ART_A, ART_B])
	assert_int(sonde.anzahl(ART_A)).is_equal(3)
	assert_int(sonde.summe_us(ART_A)).is_equal(60)
	assert_int(sonde.maximum_us(ART_A)).is_equal(30)
	assert_int(sonde.anzahl(ART_B)).is_equal(2)
	assert_int(sonde.summe_us(ART_B)).is_equal(12)
	assert_int(sonde.maximum_us(ART_B)).is_equal(7)


# --- AC-2 ---

func test_ac2_ohne_messbau_keine_uhrlesung_keine_werte() -> void:
	var sonde: EreignisKostenSonde = _sonde(false)
	_scheibe.zuwachs_setzen(100, 1)
	_lauf(sonde, [10, 30], [5]).bis(10)
	# messen_us() wuchs nie je Aufruf: die virtuelle Zeit ist nur die Summe der Ereigniskosten.
	assert_int(_scheibe.messen_us()).is_equal(45 + 100)
	assert_array(sonde.arten()).is_empty()
	assert_int(sonde.anzahl(ART_A)).is_equal(0)
	assert_int(sonde.beginnen()).is_equal(EreignisKostenSonde.KEIN_START)


# --- AC-3 ---

func _sz_lauf(messbau: bool) -> Array:
	var aufbau: SzFabrik.SzAufbau = SzFabrik.sz_bauen()
	var sonde: EreignisKostenSonde = _sonde(messbau)
	var fehler: Fehlerzaehler = Fehlerzaehler.new()
	var zeit: Spielzeit = Spielzeit.new(0)
	var systeme: Array[Fachsystem] = [aufbau.termine]
	var lauf: EreignisLauf = EreignisLauf.new(EreignisWarteschlange.new(), zeit, fehler, systeme, 7000)
	lauf.sonde_setzen(sonde)
	var phase: int = aufbau.phasen.values()[0] if not aufbau.phasen.is_empty() else PHASE
	for ereignis: Ereignis in aufbau.termine.geplante_ereignisse():
		assert_bool(lauf.ereignis_planen(ereignis, phase)).is_true()
	lauf.bis(100000)
	var schreiber: AbschnittSchreiber = AbschnittSchreiber.new()
	aufbau.termine.abschnitt_schreiben(schreiber)
	var pruef: Pruefsumme.Ergebnis = Pruefsumme.ueber_abschnitte([schreiber] as Array[AbschnittSchreiber])
	return [schreiber.werte().duplicate(true), pruef.wert, fehler.wert, zeit.sekunden(),
			aufbau.termine.behandelt_anzahl]


func test_ac3_sonde_aendert_keinen_zustand() -> void:
	var mit: Array = _sz_lauf(true)
	var ohne: Array = _sz_lauf(false)
	assert_array(mit).is_equal(ohne)
	assert_int(mit[4] as int).is_greater(0)


# --- AC-4 ---

func test_ac4_nur_maximum_ueber_c_max_faellt_durch() -> void:
	var c_max: int = _klasse_b("c_max_us")
	var sonde: EreignisKostenSonde = _sonde(true)
	_lauf(sonde, [c_max + 1], [c_max]).bis(10)
	assert_array(sonde.durchgefallen()).contains_exactly([ART_A])
	assert_int(sonde.maximum_us(ART_A)).is_equal(c_max + 1)


# --- AC-5 ---

func test_ac5_unter_schwelle_nicht_gemessen_ab_schwelle_mittelwert() -> void:
	var schwelle: int = _klasse_b("messschwelle_us")
	var sonde: EreignisKostenSonde = _sonde(true)
	_lauf(sonde, [schwelle - 1], [schwelle / 2, schwelle / 2]).bis(10)
	assert_bool(sonde.gemessen(ART_A)).is_false()
	assert_int(sonde.mittel_us(ART_A)).is_equal(EreignisKostenSonde.NICHT_GEMESSEN)
	assert_bool(sonde.gemessen(ART_B)).is_true()
	assert_int(sonde.mittel_us(ART_B)).is_equal(schwelle / 2)


func test_ac5_durchfallen_unter_schwelle_bleibt_sichtbar() -> void:
	var c_max: int = _klasse_b("c_max_us")
	var sonde: EreignisKostenSonde = _sonde(true)
	_lauf(sonde, [c_max + 1], []).bis(10)
	assert_bool(sonde.gemessen(ART_A)).is_false()
	assert_array(sonde.durchgefallen()).contains_exactly([ART_A])


# --- AC-6 ---

func test_ac6_kommando_ist_keine_ereignisart() -> void:
	var sonde: EreignisKostenSonde = _sonde(true)
	var kostensystem: KostenSystem = KostenSystem.new(&"kosten")
	kostensystem.scheibe = _scheibe
	kostensystem.kosten = {ART_A: [4], ART_B: []}
	var kommandos: TestSystemKommandos = TestSystemKommandos.new(&"kommandos")
	var systeme: Array[Fachsystem] = [kostensystem, kommandos]
	var lauf: EreignisLauf = EreignisLauf.new(EreignisWarteschlange.new(), Spielzeit.new(0),
			Fehlerzaehler.new(), systeme, 100)
	lauf.sonde_setzen(sonde)
	var ereignis: Ereignis = Ereignis.new()
	ereignis.zeit = 1
	ereignis.art = ART_A
	assert_bool(lauf.ereignis_planen(ereignis, PHASE)).is_true()
	var kommando: Kommando = Kommando.new()
	kommando.art = TestSystemKommandos.ART_B
	kommando.zeitstempel = 1
	assert_bool(lauf.kommando_einreihen(kommando, 0)).is_true()
	lauf.bis(5)
	assert_int(kommandos.angewendet_anzahl).is_equal(1)
	assert_array(sonde.arten()).contains_exactly([ART_A])
