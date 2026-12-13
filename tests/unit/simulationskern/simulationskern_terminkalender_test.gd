## Prüft den Terminkalender-Lauf (Story 017, GDD Regeln 4 bis 6, AC-03 und AC-06).
## Die Schwelle `ereignisse_je_sekunde_max` liest der Test aus `kern_regeln.json` (Klasse A).
extends GdUnitTestSuite

const FIXTURE: String = "res://tests/fixtures/simulationskern/kern_regeln.json"
const ART: StringName = &"test_zug"
const PHASE: int = 40
const T1: int = 1000
const T2: int = 1005

var _schlange: EreignisWarteschlange
var _zeit: Spielzeit
var _fehler: Fehlerzaehler


## Beobachter: merkt die Spielzeit, zu der er ein Ereignis behandelt.
class Beobachter extends TestSystemTermine:
	var zeiten_beim_behandeln: Array[int] = []
	var uhr: Spielzeit

	func ereignis_behandeln(ereignis: Ereignis) -> void:
		zeiten_beim_behandeln.append(uhr.sekunden())
		super.ereignis_behandeln(ereignis)


## Merkt, wie viele Ereignisse schon liefen, als das Kommando wirkte.
class KommandoBeobachter extends TestSystemKommandos:
	var ereignisse_davor: TestSystemTermine
	var davor_gesehen: Array[int] = []

	func kommando_anwenden(kommando: Kommando) -> Wirkung:
		davor_gesehen.append(ereignisse_davor.behandelt_anzahl)
		return super.kommando_anwenden(kommando)


func before_test() -> void:
	_schlange = EreignisWarteschlange.new()
	_zeit = Spielzeit.new(0)
	_fehler = Fehlerzaehler.new()


func _max_aus_datei() -> int:
	var daten: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(FIXTURE))
	return int(daten["klasse_a"]["ereignisse_je_sekunde_max"])


func _lauf(systeme: Array[Fachsystem], max_je_sekunde: int) -> EreignisLauf:
	return EreignisLauf.new(_schlange, _zeit, _fehler, systeme, max_je_sekunde)


func _zeiten(anzahl: int, zeit: int) -> Array[int]:
	var liste: Array[int] = []
	liste.resize(anzahl)
	liste.fill(zeit)
	return liste


func _einreihen(lauf: EreignisLauf, system: TestSystemTermine) -> void:
	for ereignis: Ereignis in system.geplante_ereignisse():
		assert_bool(lauf.ereignis_planen(ereignis, PHASE)).is_true()


func _kommando(zeit: int) -> Kommando:
	var kommando: Kommando = Kommando.new()
	kommando.art = TestSystemKommandos.ART_B
	kommando.zeitstempel = zeit
	return kommando


func _abschnitte(systeme: Array[Fachsystem]) -> Array:
	var alle: Array = []
	for system: Fachsystem in systeme:
		var schreiber: AbschnittSchreiber = AbschnittSchreiber.new()
		system.abschnitt_schreiben(schreiber)
		alle.append(schreiber.werte().duplicate(true))
	return alle


# --- AC-03 ---

func test_ereignisse_feuern_genau_bei_t1_und_t2_und_dazwischen_bleibt_alles_gleich() -> void:
	# AC-03
	var termine: Beobachter = Beobachter.new(&"ereignisse", ART, [T1, T2])
	termine.uhr = _zeit
	var stumm: TestSystemBasis = TestSystemBasis.new(&"wirtschaft")
	var systeme: Array[Fachsystem] = [stumm, termine]
	var lauf: EreignisLauf = _lauf(systeme, _max_aus_datei())
	_einreihen(lauf, termine)

	assert_int(lauf.bis(T1 - 1)).is_equal(0)
	assert_int(termine.behandelt_anzahl).is_equal(0)
	assert_int(_zeit.sekunden()).is_equal(T1 - 1)

	assert_int(lauf.bis(T1)).is_equal(1)
	var nach_t1: Array = _abschnitte(systeme)
	assert_int(_zeit.sekunden()).is_equal(T1)

	assert_int(lauf.bis(T2 - 1)).is_equal(0)
	assert_array(_abschnitte(systeme)).is_equal(nach_t1)
	assert_int(_zeit.sekunden()).is_equal(T2 - 1)

	assert_int(lauf.bis(T2)).is_equal(1)
	assert_array(termine.zeiten_beim_behandeln).is_equal([T1, T2])
	assert_int(termine.behandelt_anzahl).is_equal(2)
	assert_int(_fehler.wert).is_equal(0)


func test_leere_warteschlange_springt_zur_zielzeit_und_nie_rueckwaerts() -> void:
	var systeme: Array[Fachsystem] = []
	var lauf: EreignisLauf = _lauf(systeme, 10)

	assert_int(lauf.bis(500)).is_equal(0)
	assert_int(_zeit.sekunden()).is_equal(500)
	lauf.bis(400)
	assert_int(_zeit.sekunden()).is_equal(500)


func test_ereignis_nach_der_zielzeit_bleibt_in_der_warteschlange() -> void:
	var termine: TestSystemTermine = TestSystemTermine.new(&"ereignisse", ART, [T2])
	var systeme: Array[Fachsystem] = [termine]
	var lauf: EreignisLauf = _lauf(systeme, 10)
	_einreihen(lauf, termine)

	lauf.bis(T1)

	assert_int(_schlange.groesse()).is_equal(1)
	assert_int(termine.behandelt_anzahl).is_equal(0)


# --- AC-06 ---

func test_hoechstzahl_plus_zwei_und_zwei_kommandos_verschiebt_genau_zwei() -> void:
	# AC-06
	var grenze: int = _max_aus_datei()
	var termine: TestSystemTermine = TestSystemTermine.new(&"ereignisse", ART, _zeiten(grenze + 2, T1))
	var kommandos: TestSystemKommandos = TestSystemKommandos.new(&"wirtschaft")
	var systeme: Array[Fachsystem] = [kommandos, termine]
	var lauf: EreignisLauf = _lauf(systeme, grenze)
	_einreihen(lauf, termine)
	assert_bool(lauf.kommando_einreihen(_kommando(T1), 0)).is_true()
	assert_bool(lauf.kommando_einreihen(_kommando(T1), 1)).is_true()

	var gelaufen: int = lauf.bis(T1)

	assert_int(gelaufen).is_equal(grenze + 2)
	assert_int(termine.behandelt_anzahl).is_equal(grenze)
	assert_int(kommandos.angewendet_anzahl).is_equal(2)
	assert_int(_fehler.wert).is_equal(2)
	assert_int(lauf.ereignisse_in_sekunde()).is_equal(grenze)
	assert_int(_zeit.sekunden()).is_equal(T1)
	# Die in Schlüsselreihenfolge letzten beiden (Nummer grenze, grenze + 1) wandern nach t + 1.
	assert_int(_schlange.groesse()).is_equal(2)
	for i: int in 2:
		var ereignis: Ereignis = _schlange.vorschau()
		var schluessel: EreignisSchluessel = _schlange.naechster_schluessel()
		assert_int(ereignis.zeit).is_equal(T1 + 1)
		assert_int(ereignis.nummer).is_equal(grenze + i)
		assert_int(ereignis.quelle).is_equal(0)
		assert_int(schluessel.hoch).is_equal(((T1 + 1) << 8) + PHASE)
		assert_int(schluessel.tief).is_equal(grenze + i)
		_schlange.entnehmen()


func test_verschobene_ereignisse_laufen_in_t_plus_1_und_e_bleibt() -> void:
	# AC-06
	var termine: Beobachter = Beobachter.new(&"ereignisse", ART, _zeiten(5, T1))
	termine.uhr = _zeit
	var systeme: Array[Fachsystem] = [termine]
	var lauf: EreignisLauf = _lauf(systeme, 3)
	_einreihen(lauf, termine)

	lauf.bis(T1)
	assert_int(termine.behandelt_anzahl).is_equal(3)
	assert_int(_fehler.wert).is_equal(2)

	lauf.bis(T1 + 1)
	assert_int(termine.behandelt_anzahl).is_equal(5)
	assert_int(_fehler.wert).is_equal(2)
	assert_array(termine.zeiten_beim_behandeln).is_equal([T1, T1, T1, T1 + 1, T1 + 1])
	assert_int(termine.behandelt[3].nummer).is_equal(3)
	assert_int(termine.behandelt[4].nummer).is_equal(4)


func test_kommandos_zaehlen_nicht_zur_hoechstzahl() -> void:
	# AC-06
	var termine: TestSystemTermine = TestSystemTermine.new(&"ereignisse", ART, _zeiten(2, T1))
	var kommandos: TestSystemKommandos = TestSystemKommandos.new(&"wirtschaft")
	var systeme: Array[Fachsystem] = [kommandos, termine]
	var lauf: EreignisLauf = _lauf(systeme, 2)
	_einreihen(lauf, termine)
	lauf.kommando_einreihen(_kommando(T1), 0)
	lauf.kommando_einreihen(_kommando(T1), 1)
	lauf.kommando_einreihen(_kommando(T1), 2)

	lauf.bis(T1)

	assert_int(termine.behandelt_anzahl).is_equal(2)
	assert_int(kommandos.angewendet_anzahl).is_equal(3)
	assert_int(_fehler.wert).is_equal(0)
	assert_bool(_schlange.ist_leer()).is_true()


func test_kommando_laeuft_nach_allen_ereignissen_seiner_sekunde() -> void:
	# GDD Regel 13: ein Kommando wirkt als Letztes in seiner Sekunde.
	var termine: TestSystemTermine = TestSystemTermine.new(&"ereignisse", ART, _zeiten(2, T1))
	var kommandos: KommandoBeobachter = KommandoBeobachter.new(&"wirtschaft")
	kommandos.ereignisse_davor = termine
	var systeme: Array[Fachsystem] = [kommandos, termine]
	var lauf: EreignisLauf = _lauf(systeme, 10)
	# Kommando zuerst eingereiht: die Ordnung kommt aus dem Schlüssel, nicht aus der Folge.
	lauf.kommando_einreihen(_kommando(T1), 0)
	_einreihen(lauf, termine)

	lauf.bis(T1)

	assert_int(termine.behandelt_anzahl).is_equal(2)
	assert_int(kommandos.angewendet_anzahl).is_equal(1)
	assert_int(_fehler.wert).is_equal(0)
	assert_array(kommandos.davor_gesehen).is_equal([2])


func test_kommando_ohne_besitzer_oder_doppelter_index_zaehlt_als_fehler() -> void:
	var kommandos: TestSystemKommandos = TestSystemKommandos.new(&"wirtschaft")
	var systeme: Array[Fachsystem] = [kommandos]
	var lauf: EreignisLauf = _lauf(systeme, 10)
	var fremd: Kommando = Kommando.new()
	fremd.art = &"unbekannte_art"

	assert_bool(lauf.kommando_einreihen(fremd, 0)).is_false()
	assert_bool(lauf.kommando_einreihen(_kommando(T1), 5)).is_true()
	assert_bool(lauf.kommando_einreihen(_kommando(T1), 5)).is_false()
	assert_int(_fehler.wert).is_equal(2)


func test_ereignis_ohne_besitzer_wird_verworfen_und_gezaehlt() -> void:
	var systeme: Array[Fachsystem] = [TestSystemBasis.new(&"wirtschaft")]
	var lauf: EreignisLauf = _lauf(systeme, 10)
	var ereignis: Ereignis = Ereignis.new()
	ereignis.zeit = T1
	ereignis.art = &"niemandes_art"
	lauf.ereignis_planen(ereignis, PHASE)

	assert_int(lauf.bis(T1)).is_equal(0)
	assert_int(_fehler.wert).is_equal(1)
	assert_bool(_schlange.ist_leer()).is_true()


func test_ereignis_aus_der_vergangenheit_laeuft_in_der_aktuellen_sekunde() -> void:
	_zeit = Spielzeit.new(2000)
	var termine: Beobachter = Beobachter.new(&"ereignisse", ART, [T1])
	termine.uhr = _zeit
	var systeme: Array[Fachsystem] = [termine]
	var lauf: EreignisLauf = _lauf(systeme, 10)
	_einreihen(lauf, termine)

	lauf.bis(2000)

	assert_array(termine.zeiten_beim_behandeln).is_equal([2000])
	assert_int(_zeit.sekunden()).is_equal(2000)
