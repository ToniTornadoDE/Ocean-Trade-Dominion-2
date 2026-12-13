## Prüft Ereignisschlüssel und Warteschlange (Story 016, GDD Regeln 5 und 6, AC-04, AC-05).
extends GdUnitTestSuite


func _ereignis(zeit: int, quelle: int, nummer: int) -> Ereignis:
	var e: Ereignis = Ereignis.new()
	e.zeit = zeit
	e.quelle = quelle
	e.nummer = nummer
	return e


func test_schluessel_aus_ac04_ist_459288576040_73014444035() -> void:
	# AC-04
	var s: EreignisSchluessel = EreignisSchluessel.bilden(1794096000, 40, 17, 3)

	assert_int(s.hoch).is_equal(459288576040)
	assert_int(s.tief).is_equal(73014444035)


func test_abarbeitung_ist_lexikografisch_bei_verwuerfelter_einfuegefolge() -> void:
	# AC-04
	var q: EreignisWarteschlange = EreignisWarteschlange.new()
	var f: Fehlerzaehler = Fehlerzaehler.new()
	# [zeit, phase, quelle, nummer] in verwürfelter Folge
	var eingabe: Array[Array] = [
		[100, 40, 17, 3], [101, 0, 0, 0], [100, 40, 17, 2], [100, 10, 99, 9],
		[100, 40, 5, 7], [99, 255, 0, 1], [100, 40, 17, 4], [100, 41, 1, 0],
	]
	var erwartet: Array[Array] = [
		[99, 255, 0, 1], [100, 10, 99, 9], [100, 40, 5, 7], [100, 40, 17, 2],
		[100, 40, 17, 3], [100, 40, 17, 4], [100, 41, 1, 0], [101, 0, 0, 0],
	]
	for z: Array in eingabe:
		assert_bool(q.planen(_ereignis(z[0], z[2], z[3]), z[1], f)).is_true()

	var ausgabe: Array[Array] = []
	while not q.ist_leer():
		var s: EreignisSchluessel = q.naechster_schluessel()
		var e: Ereignis = q.entnehmen()
		ausgabe.append([e.zeit, s.hoch & 255, e.quelle, e.nummer])

	assert_array(ausgabe).is_equal(erwartet)
	assert_int(f.wert).is_equal(0)


func test_kommando_laeuft_nach_phase_254_derselben_sekunde() -> void:
	# AC-04
	var q: EreignisWarteschlange = EreignisWarteschlange.new()
	var f: Fehlerzaehler = Fehlerzaehler.new()
	var kommando: EreignisSchluessel = EreignisSchluessel.fuer_kommando(500, 0)
	var spaet: EreignisSchluessel = EreignisSchluessel.bilden(
			500, 254, EreignisSchluessel.QUELLE_MAX, EreignisSchluessel.NUMMER_MAX)

	assert_int(EreignisSchluessel.vergleichen(spaet, kommando)).is_equal(-1)
	assert_int(kommando.hoch & 255).is_equal(255)
	assert_int(kommando.tief).is_equal(0)
	# Reihenfolge mehrerer Kommandos folgt dem Log-Index
	assert_int(EreignisSchluessel.vergleichen(
			EreignisSchluessel.fuer_kommando(500, 4), EreignisSchluessel.fuer_kommando(500, 5))).is_equal(-1)
	q.planen(_ereignis(500, 3, 0), 255, f)
	q.planen(_ereignis(500, 0, 0), 254, f)
	assert_int(q.entnehmen().quelle).is_equal(0)
	assert_int(q.entnehmen().quelle).is_equal(3)


func test_ereignis_mit_kleinerem_oder_gleichem_schluessel_wird_nicht_geplant() -> void:
	# AC-05
	var q: EreignisWarteschlange = EreignisWarteschlange.new()
	var f: Fehlerzaehler = Fehlerzaehler.new()
	q.planen(_ereignis(100, 7, 1), 40, f)
	q.entnehmen()

	assert_bool(q.planen(_ereignis(100, 7, 0), 40, f)).is_false()
	assert_int(f.wert).is_equal(1)
	assert_bool(q.planen(_ereignis(100, 7, 1), 40, f)).is_false()
	assert_int(f.wert).is_equal(2)
	assert_bool(q.planen(_ereignis(99, 9, 9), 255, f)).is_false()
	assert_int(f.wert).is_equal(3)
	assert_bool(q.ist_leer()).is_true()
	# Größerer Schlüssel wird geplant, E bleibt.
	assert_bool(q.planen(_ereignis(100, 7, 2), 40, f)).is_true()
	assert_int(f.wert).is_equal(3)
	assert_int(q.groesse()).is_equal(1)


func test_nach_laufendes_beenden_gilt_keine_untere_grenze() -> void:
	var q: EreignisWarteschlange = EreignisWarteschlange.new()
	var f: Fehlerzaehler = Fehlerzaehler.new()
	q.planen(_ereignis(100, 7, 1), 40, f)
	q.entnehmen()
	q.laufendes_beenden()

	assert_bool(q.planen(_ereignis(50, 0, 0), 0, f)).is_true()
	assert_int(f.wert).is_equal(0)


func test_zeit_ueber_2_hoch_33_minus_1_wird_nicht_geplant() -> void:
	var q: EreignisWarteschlange = EreignisWarteschlange.new()
	var f: Fehlerzaehler = Fehlerzaehler.new()

	assert_bool(q.planen(_ereignis(8589934591, 1, 0), 0, f)).is_true()
	assert_bool(q.planen(_ereignis(8589934592, 1, 0), 0, f)).is_false()
	assert_bool(q.planen(_ereignis(-1, 1, 0), 0, f)).is_false()
	assert_bool(q.planen(_ereignis(5, 1, 0), 256, f)).is_false()
	assert_bool(q.planen(_ereignis(5, 1, 4294967296), 0, f)).is_false()
	assert_int(f.wert).is_equal(4)
	assert_int(q.groesse()).is_equal(1)


func test_leere_warteschlange_hat_keinen_schluessel() -> void:
	var q: EreignisWarteschlange = EreignisWarteschlange.new()

	assert_object(q.naechster_schluessel()).is_null()
	assert_object(q.vorschau()).is_null()
	assert_object(q.entnehmen()).is_null()


func test_gleicher_schluessel_behaelt_einfuegefolge() -> void:
	var q: EreignisWarteschlange = EreignisWarteschlange.new()
	var f: Fehlerzaehler = Fehlerzaehler.new()
	var a: Ereignis = _ereignis(10, 1, 1)
	var b: Ereignis = _ereignis(10, 1, 1)
	q.planen(a, 5, f)
	q.planen(b, 5, f)

	assert_bool(q.entnehmen() == a).is_true()
	assert_bool(q.entnehmen() == b).is_true()
