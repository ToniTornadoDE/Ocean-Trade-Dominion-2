## Kontingente, Ergebnis je Eingriff und Rest (Story 035): AC-29, AC-39, AC-81 und der Kern-Teil von AC-84.
extends GdUnitTestSuite

const T: int = 100
const SEED: int = 4242
const D: int = 7
const ART_MASSNAHME: StringName = &"test_massnahme"
const SCHLUESSEL: StringName = &"wirtschaft"


## Testsystem: jedes Kommando der drei Investitionsarten und der Maßnahme addiert [constant D].
class Addierer extends TestSystemBasis:
	func _init() -> void:
		super._init(SCHLUESSEL)

	func kommandoarten() -> Array[StringName]:
		return [ART_MASSNAHME, &"linie_kaufen", &"kai_kaufen", &"linie_aufloesen"]

	func kommando_anwenden(_kommando: Kommando) -> Wirkung:
		zustandswert += D
		return Wirkung.new()

	func kopieren() -> Fachsystem:
		var kopie: Addierer = Addierer.new()
		kopie.zustandswert = zustandswert
		return kopie


var _v: KernFork.Verlauf
var _dienst: KommandoDienst
var _nachweis: TestNachweis


func before_test() -> void:
	_nachweis = TestNachweis.new()


func _verlauf_bauen() -> void:
	_v = KernFork.Verlauf.new()
	_v.systeme = [Addierer.new()]
	_v.schlange = EreignisWarteschlange.new()
	_v.spielzeit = Spielzeit.new(T)
	_v.fehler = Fehlerzaehler.new()
	_v.besitz = Besitz.new()
	_v.log = KommandoLog.new()
	_v.zufall = ZufallZustand.new()
	_v.welt_seed = SEED
	_v.lauf = EreignisLauf.new(_v.schlange, _v.spielzeit, _v.fehler, _v.systeme, 100)
	_dienst = KommandoDienst.new(_v.systeme, _v.lauf, _v.spielzeit, _v.besitz, _v.log, _v.fehler)


# Sendet die Eingriffe in der Reihenfolge von [param arten]; gibt Zwischenstand-Fork und die Eingriffs-IDs zurück.
func _haupt(arten: Array[StringName]) -> Array:
	_verlauf_bauen()
	var zwischenstand: KernFork = KernFork.erzeugen(&"kontrolle", KernFork.KEIN_ERSATZ, _v)
	var ids: Array[int] = []
	for art: StringName in arten:
		var k: Kommando = Kommando.new()
		k.art = art
		k.besitzer = KommandoDienst.BESITZER_SPIELER
		k.nutzdaten[KommandoDienst.NUTZ_EINGRIFF] = true
		var ergebnis: PruefErgebnis = _dienst.kommando_senden(k)
		assert_bool(ergebnis.angenommen).is_true()
		ids.append(ergebnis.eingriff_id)
	_v.lauf.bis(T + 20)
	return [zwischenstand, ids]


func _halt() -> HaltMarke:
	var halt: HaltMarke = HaltMarke.new()
	halt.t_s = T + 20
	halt.vor_log_index = -1
	return halt


func _wert(lauf: Kontrollverlauf) -> int:
	return (lauf.fork().systeme()[0] as TestSystemBasis).zustandswert


func _haupt_wert() -> int:
	return (_v.systeme[0] as TestSystemBasis).zustandswert


func _massnahmen(n: int) -> Array[StringName]:
	var arten: Array[StringName] = []
	for i: int in n:
		arten.append(ART_MASSNAHME)
	return arten


# Rechnet alle Verläufe und gibt [ids, werte] zurück; werte[-1] gehört zu ID 0, wenn der Plan sie hat.
func _rechnen(planer: KontrollPlaner, arten: Array[StringName]) -> Dictionary:
	var aufbau: Array = _haupt(arten)
	var ids: Array[int] = []
	ids.assign(aufbau[1])
	var verlaeufe: Array[Kontrollverlauf] = planer.verlaeufe_rechnen(aufbau[0], _v.log, _halt(), ids, arten, _nachweis)
	var einzel: Array[int] = []
	var ohne_alle: int = 0
	var geplant: Array[int] = []
	for aufruf: TestNachweis.HaltAufruf in _nachweis.halt_aufrufe:
		geplant.append(aufruf.ohne_eingriff)
	for lauf: Kontrollverlauf in verlaeufe:
		assert_bool(lauf.ist_fertig()).is_true()
	var plan: Array[int] = planer.plaene(ids, arten)
	for n: int in verlaeufe.size():
		if plan[n] == Kennungen.KEIN_EINGRIFF:
			ohne_alle = _wert(verlaeufe[n])
		else:
			einzel.append(_wert(verlaeufe[n]))
	return {"ids": ids, "plan": plan, "geplant": geplant, "einzel": einzel, "ohne_alle": ohne_alle}


# AC-29
func test_ac29_ergebnisse_und_rest_nach_formel() -> void:
	# Act / Assert
	var ergebnisse: Array[int] = KontrollPlaner.ergebnisse(120000, [100000, 110000])
	assert_array(ergebnisse).is_equal([20000, 10000])
	assert_int(KontrollPlaner.rest(120000, 85000, ergebnisse)).is_equal(5000)


func test_ac29_k_gleich_1_rest_null_k_gleich_0_kein_ergebnis_negative_bleiben() -> void:
	# Act / Assert
	var eins: Array[int] = KontrollPlaner.ergebnisse(120000, [100000])
	assert_int(KontrollPlaner.rest(120000, 85000, eins)).is_equal(0)
	var null_k: Array[int] = KontrollPlaner.ergebnisse(120000, [])
	assert_array(null_k).is_empty()
	assert_int(KontrollPlaner.rest(120000, 85000, null_k)).is_equal(0)
	assert_array(KontrollPlaner.ergebnisse(100, [150, 90])).is_equal([-50, 10])
	assert_int(KontrollPlaner.rest(100, 40, [-50, 10])).is_equal(100 - 40 - (-40))


# AC-39
func test_ac39_ein_eingriff_mehr_als_grenze_wirkt_aber_ohne_verlauf_rest_ist_d() -> void:
	# Arrange
	var planer: KontrollPlaner = KontrollPlaner.new()
	var n: int = planer.eingriffe_nachweis_max + 1
	# Act
	var r: Dictionary = _rechnen(planer, _massnahmen(n))
	# Assert
	assert_int(_haupt_wert()).is_equal(n * D)
	var ids: Array[int] = []
	ids.assign(r["ids"])
	assert_array(r["plan"]).is_equal([ids[0], ids[1], ids[2], 0])
	assert_bool((r["plan"] as Array).has(ids[n - 1])).is_false()
	var ergebnisse: Array[int] = KontrollPlaner.ergebnisse(_haupt_wert(), r["einzel"])
	assert_array(ergebnisse).is_equal([D, D, D])
	assert_int(KontrollPlaner.rest(_haupt_wert(), r["ohne_alle"], ergebnisse)).is_equal(D)


# AC-81
func test_ac81_zwei_kontingente_in_log_reihenfolge_sechs_verlaeufe_rest_d() -> void:
	# Arrange
	var planer: KontrollPlaner = KontrollPlaner.new()
	var arten: Array[StringName] = [&"linie_kaufen", ART_MASSNAHME, ART_MASSNAHME, ART_MASSNAHME, &"kai_kaufen", &"linie_aufloesen"]
	# Act
	var r: Dictionary = _rechnen(planer, arten)
	# Assert
	var ids: Array[int] = []
	ids.assign(r["ids"])
	assert_int(_haupt_wert()).is_equal(6 * D)
	assert_array(r["plan"]).is_equal([ids[0], ids[1], ids[2], ids[3], ids[4], 0])
	assert_int((r["plan"] as Array).size()).is_equal(6)
	assert_bool((r["plan"] as Array).has(ids[5])).is_false()
	assert_array(r["geplant"]).is_equal(r["plan"])
	var ergebnisse: Array[int] = KontrollPlaner.ergebnisse(_haupt_wert(), r["einzel"])
	assert_int(ergebnisse.size()).is_equal(5)
	assert_int(KontrollPlaner.rest(_haupt_wert(), r["ohne_alle"], ergebnisse)).is_equal(D)


func test_ein_platz_hat_keinen_verlauf_ohne_alle() -> void:
	# Arrange / Act
	var plan: Array[int] = KontrollPlaner.new().plaene([5], [ART_MASSNAHME])
	# Assert
	assert_array(plan).is_equal([5])
	assert_array(KontrollPlaner.new().plaene([], [])).is_empty()


# AC-84 (Kern-Teil)
func test_ac84_inv1_verletzt_datei_abgelehnt_vorgaben_protokoll_zustand_unveraendert() -> void:
	# Arrange
	var aufbau: Array = _haupt([ART_MASSNAHME])
	var zwischenstand: KernFork = aufbau[0]
	var verwaltung: KontrollVerwaltung = KontrollVerwaltung.new(2, 3, _nachweis)
	verwaltung.zwischenstand_anlegen(zwischenstand, 0)
	var abdruck_vorher: Array[int] = verwaltung.abdruck()
	var summe_vorher: int = zwischenstand.zustand_pruefsumme()
	# Act
	var planer: KontrollPlaner = KontrollPlaner.aus_klasse_b({"eingriffe_nachweis_max": "3", "investitionen_nachweis_max": "3"})
	# Assert
	assert_bool(planer.abgelehnt()).is_true()
	assert_int(planer.eingriffe_nachweis_max).is_equal(3)
	assert_int(planer.investitionen_nachweis_max).is_equal(2)
	assert_int(planer.protokoll().size()).is_equal(1)
	assert_array(verwaltung.abdruck()).is_equal(abdruck_vorher)
	assert_int(zwischenstand.zustand_pruefsumme()).is_equal(summe_vorher)
	assert_int(verwaltung.zwischenstand_anzahl()).is_equal(1)


func test_ac84_grenzfaelle_von_inv1() -> void:
	# Act / Assert
	assert_bool(KontrollPlaner.aus_klasse_b({"eingriffe_nachweis_max": "4", "investitionen_nachweis_max": "1"}).abgelehnt()).is_false()
	assert_bool(KontrollPlaner.aus_klasse_b({"eingriffe_nachweis_max": "1", "investitionen_nachweis_max": "2"}).abgelehnt()).is_true()
	assert_bool(KontrollPlaner.aus_klasse_b({"eingriffe_nachweis_max": "3", "investitionen_nachweis_max": "0"}).abgelehnt()).is_true()
	assert_bool(KontrollPlaner.aus_klasse_b({"eingriffe_nachweis_max": "3"}).abgelehnt()).is_true()
	var gut: KontrollPlaner = KontrollPlaner.aus_klasse_b({"eingriffe_nachweis_max": "2", "investitionen_nachweis_max": "3"})
	assert_bool(gut.abgelehnt()).is_false()
	assert_int(gut.eingriffe_nachweis_max).is_equal(2)
	assert_int(gut.investitionen_nachweis_max).is_equal(3)
	assert_array(gut.protokoll()).is_empty()
