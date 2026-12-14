## Prüft ZielWahl (Fracht Story 006, GDD Regel 4 und Formel `ziel`, AC-1, AC-2; TR-fracht-003,
## TR-fracht-004). Welt `FN-Welt12`, Regeldaten `R0`, alle Wellen bei 0: `anz_eff` = `basis`.
extends GdUnitTestSuite

const HAMBURG: int = 1
const ROTTERDAM: int = 2
const W_GDD: int = 2555591991
const ZWEI_HOCH_32_MINUS_1: int = 4294967295


func _anz_eff() -> Dictionary[int, int]:
	var d: Dictionary[int, int] = {}
	for h: int in FnWelt12.haefen():
		d[h] = FnWelt12.basis(h)
	return d


func _regionen() -> Dictionary[int, int]:
	var d: Dictionary[int, int] = {}
	for h: int in FnWelt12.haefen():
		d[h] = FnWelt12.region(h)
	return d


func _wahl(w0: int, faktor: int, wartend: Dictionary[int, int], fehler: Fehlerzaehler) -> ZielWahl.Ergebnis:
	return ZielWahl.waehlen(HAMBURG, w0, _anz_eff(), _regionen(), wartend, faktor, 600, fehler)


# AC-1: Tabelle mit W, r und Ziel.
func test_ac1_tabelle() -> void:
	var fehler: Fehlerzaehler = Fehlerzaehler.new()
	var leer: Dictionary[int, int] = {}
	var deckel: Dictionary[int, int] = {ROTTERDAM: 600}
	var zeilen: Array = [
		[W_GDD, 4, leer, 1260, 749, 6],
		[0, 4, leer, 1260, 0, 2],
		[ZWEI_HOCH_32_MINUS_1, 4, leer, 1260, 1259, 12],
		[W_GDD, 1, leer, 900, 535, 9],
		[W_GDD, 4, deckel, 780, 464, 9],
	]
	for z: Array in zeilen:
		var e: ZielWahl.Ergebnis = _wahl(z[0], z[1], z[2], fehler)
		assert_int(e.gesamt).is_equal(z[3])
		assert_int(e.r).is_equal(z[4])
		assert_int(e.ziel).is_equal(z[5])
	assert_int(fehler.wert).is_equal(0)


# AC-2: Hamburg ist nie das Ziel.
func test_ac2_nie_ursprung() -> void:
	var fehler: Fehlerzaehler = Fehlerzaehler.new()
	var leer: Dictionary[int, int] = {}
	var werte: Array[int] = [0, 2147483648, ZWEI_HOCH_32_MINUS_1]
	for i: int in 1000:
		werte.append(ZwStub.rueckfall(HAMBURG, 1, i))
	for w0: int in werte:
		var e: ZielWahl.Ergebnis = _wahl(w0, 4, leer, fehler)
		assert_bool(e.hat_ziel()).is_true()
		assert_int(e.ziel).is_not_equal(HAMBURG)
	assert_int(fehler.wert).is_equal(0)


# Alle Ziele am Deckel: W = 0, kein Aufruf von zufall_bereich (Fehlerzähler bliebe sonst 1), kein Ziel.
func test_alle_am_deckel_kein_ziel() -> void:
	var fehler: Fehlerzaehler = Fehlerzaehler.new()
	var voll: Dictionary[int, int] = {}
	for h: int in FnWelt12.haefen():
		voll[h] = 600
	var e: ZielWahl.Ergebnis = _wahl(W_GDD, 4, voll, fehler)
	assert_int(e.gesamt).is_equal(0)
	assert_int(e.r).is_equal(-1)
	assert_bool(e.hat_ziel()).is_false()
	assert_int(fehler.wert).is_equal(0)


# Der Deckel gilt ab deckel_teu: 599 zählt noch, 600 nicht.
func test_deckelgrenze() -> void:
	var fehler: Fehlerzaehler = Fehlerzaehler.new()
	var knapp: Dictionary[int, int] = {ROTTERDAM: 599}
	assert_int(_wahl(W_GDD, 4, knapp, fehler).gesamt).is_equal(1260)
	var voll: Dictionary[int, int] = {ROTTERDAM: 600}
	assert_int(_wahl(W_GDD, 4, voll, fehler).gesamt).is_equal(780)


# Die Eingaben bleiben unverändert.
func test_wirkungsfrei() -> void:
	var fehler: Fehlerzaehler = Fehlerzaehler.new()
	var anz: Dictionary[int, int] = _anz_eff()
	var vorher: Dictionary[int, int] = anz.duplicate()
	ZielWahl.waehlen(HAMBURG, W_GDD, anz, _regionen(), {}, 4, 600, fehler)
	assert_dict(anz).is_equal(vorher)
