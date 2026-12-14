## Prüft Kennung und Fehlaufrufe von `abfahrt_reservieren` (Liniennetz Story 012, AC-14, AC-38 Teil
## `abfahrt_reservieren`, AC-39) sowie die Anbindung der Wirkung `linie_aufloesen` (AC-B1, AC-B2).
extends GdUnitTestSuite

const SPIELER: int = 1
const QUELLE: int = 8388608
const T0: int = 1794090000
const TAKT: int = 21600
const SchiffeFake: GDScript = preload("res://tests/fixtures/liniennetz-und-takt/schiffe_api_fake.gd")
const FrachtFake: GDScript = preload("res://tests/fixtures/liniennetz-und-takt/fracht_api_fake.gd")


func _haus() -> Liniennetz:
	var regeln: LiniennetzRegeldaten.Pruefung = LiniennetzRegeldaten.pruefen(
			[86400, 43200, 28800, 21600] as Array[int], 4, 12, 6, 250)
	var haus: Liniennetz = Liniennetz.new(
			KernEinstellungen.new(), regeln.regeldaten, WeltLeser.aus_abschnitt(WeltMini.daten()))
	haus.fehler_port_setzen(FehlerPort.new())
	haus.zustand().setzen(Linie.new(QUELLE, SPIELER, [1, 2] as Array[int], 3))
	return haus


func _fehler(haus: Liniennetz) -> int:
	return haus._fehler_port.wert()


func _abschnittstext(haus: Liniennetz) -> String:
	var l: Linie = haus.zustand().linie(QUELLE) if haus.zustand().hat(QUELLE) else null
	if l == null:
		return "-"
	return "%d|%d|%d|%d|%d|%d" % [l.zaehler_abfahrt, l.hin.letzte_abfahrt, l.zurueck.letzte_abfahrt,
			l.status, l.hin.abstaende.size(), haus.zustand().anzahl()]


func test_ac14_kennungen_zaehlen_je_linie_hoch() -> void:
	var haus: Liniennetz = _haus()
	var a: LiniennetzApi.Reservierung = haus.api().abfahrt_reservieren(QUELLE, Linie.Richtung.HIN, T0)
	var b: LiniennetzApi.Reservierung = haus.api().abfahrt_reservieren(QUELLE, Linie.Richtung.ZURUECK, T0)
	assert_int(a.abfahrt.quelle).is_equal(QUELLE)
	assert_int(a.abfahrt.zaehler).is_equal(0)
	assert_int(b.abfahrt.quelle).is_equal(QUELLE)
	assert_int(b.abfahrt.zaehler).is_equal(1)
	assert_bool(a.abfahrt.gleich(b.abfahrt)).is_false()
	assert_int(haus.zustand().linie(QUELLE).zaehler_abfahrt).is_equal(2)
	assert_array(haus.zustand().linie(QUELLE).hin.abstaende).is_empty()
	assert_array(haus.zustand().linie(QUELLE).zurueck.abstaende).is_empty()
	assert_int(_fehler(haus)).is_equal(0)


func test_ac14_zustand_hat_keine_liste_offener_abfahrten() -> void:
	var haus: Liniennetz = _haus()
	haus.api().abfahrt_reservieren(QUELLE, Linie.Richtung.HIN, T0)
	var vorher: int = _zaehle_felder(haus.zustand().linie(QUELLE))
	haus.api().abfahrt_reservieren(QUELLE, Linie.Richtung.HIN, T0)
	# Nur der Zähler wächst; kein Feld der Linie sammelt Abfahrten.
	assert_int(_zaehle_felder(haus.zustand().linie(QUELLE))).is_equal(vorher)
	for eigenschaft: Dictionary in haus.zustand().linie(QUELLE).get_property_list():
		assert_bool(String(eigenschaft["name"]).contains("offen")).is_false()


func _zaehle_felder(l: Linie) -> int:
	return l.hin.abstaende.size() + l.zurueck.abstaende.size() + l.haefen.size()


func test_ac38_unbekannte_linie_meldet_und_aendert_nichts() -> void:
	var haus: Liniennetz = _haus()
	var vorher: String = _abschnittstext(haus)
	for i: int in 2:
		var r: LiniennetzApi.Reservierung = haus.api().abfahrt_reservieren(99, Linie.Richtung.HIN, T0)
		assert_int(r.t_abfahrt).is_equal(T0)
		assert_object(r.abfahrt).is_null()
		assert_int(r.kennung).is_equal(0)
		assert_int(_fehler(haus)).is_equal(i + 1)
	assert_str(_abschnittstext(haus)).is_equal(vorher)


func test_ac38_aufgeloeste_linie_meldet_und_aendert_nichts() -> void:
	var haus: Liniennetz = _haus()
	haus.zustand().linie(QUELLE).status = Linie.Status.AUFGELOEST
	var vorher: String = _abschnittstext(haus)
	for i: int in 2:
		var r: LiniennetzApi.Reservierung = haus.api().abfahrt_reservieren(QUELLE, Linie.Richtung.HIN, T0)
		assert_int(r.t_abfahrt).is_equal(T0)
		assert_object(r.abfahrt).is_null()
		assert_int(_fehler(haus)).is_equal(i + 1)
	assert_str(_abschnittstext(haus)).is_equal(vorher)


func test_ac39_erschoepfter_zaehler_gibt_t_bereit_ohne_kennung() -> void:
	var haus: Liniennetz = _haus()
	var l: Linie = haus.zustand().linie(QUELLE)
	l.zaehler_abfahrt = AbfahrtKennung.LETZTER_ZAEHLER
	l.hin.letzte_abfahrt = T0 - 5
	# Der letzte Zähler 2^32-1 ist noch vergebbar.
	var letzte: LiniennetzApi.Reservierung = haus.api().abfahrt_reservieren(QUELLE, Linie.Richtung.HIN, T0)
	assert_int(letzte.abfahrt.zaehler).is_equal(4294967295)
	assert_int(_fehler(haus)).is_equal(0)
	var gehalten: int = l.hin.letzte_abfahrt
	var vorher: String = _abschnittstext(haus)
	var r: LiniennetzApi.Reservierung = haus.api().abfahrt_reservieren(QUELLE, Linie.Richtung.HIN, T0 + 1)
	assert_int(r.t_abfahrt).is_equal(T0 + 1)
	assert_object(r.abfahrt).is_null()
	assert_int(l.hin.letzte_abfahrt).is_equal(gehalten)
	assert_int(_fehler(haus)).is_equal(1)
	assert_str(_abschnittstext(haus)).is_equal(vorher)


func test_kennung_hilfen() -> void:
	var l: Linie = Linie.new(QUELLE, SPIELER, [1, 2] as Array[int], 3)
	assert_bool(AbfahrtKennung.erschoepft(l)).is_false()
	l.zaehler_abfahrt = AbfahrtKennung.ZAEHLER_ERSCHOEPFT
	assert_bool(AbfahrtKennung.erschoepft(l)).is_true()
	assert_object(AbfahrtKennung.vergeben(l)).is_null()
	assert_int(l.zaehler_abfahrt).is_equal(AbfahrtKennung.ZAEHLER_ERSCHOEPFT)


# Verdrahtet wie der Kern: Register des Aufrufers `liniennetz` mit beiden Fakes.
func _verdrahten(haus: Liniennetz, schiffe: SchiffeApi, fracht: FrachtApi) -> ApiRegister:
	var angebot: Dictionary = {
		ApiRegister.angebot_schluessel(&"fracht", &"FrachtApi"): fracht,
		ApiRegister.angebot_schluessel(&"schiffe", &"SchiffeApi"): schiffe}
	var register: ApiRegister = ApiRegister.new(&"liniennetz", angebot)
	haus.apis_verdrahten(register)
	return register


func _aufloesen_kommando(linie: int, besitzer: int) -> Kommando:
	var k: Kommando = Kommando.new()
	k.art = Liniennetz.ART_LINIE_AUFLOESEN
	k.besitzer = besitzer
	k.nutzdaten[Liniennetz.NUTZ_LINIE] = linie
	return k


func test_ac_b1_kommando_ruft_die_wirkung_schiffe_vor_fracht() -> void:
	var haus: Liniennetz = _haus()
	var schiffe: SchiffeApi = SchiffeFake.new()
	var fracht: FrachtApi = FrachtFake.new()
	assert_str(_verdrahten(haus, schiffe, fracht).fehler()).is_empty()
	haus.kommando_anwenden(_aufloesen_kommando(QUELLE, SPIELER))
	assert_int(haus.zustand().linie(QUELLE).status).is_equal(Linie.Status.AUFGELOEST)
	assert_array(schiffe.get("aufgeloest")).is_equal([QUELLE])
	assert_array(fracht.get("aufgeloest")).is_equal([QUELLE])
	# Zweites Kommando: Kette lehnt ab, keine zweite Meldung, E steigt beim Spieler.
	haus.kommando_anwenden(_aufloesen_kommando(QUELLE, SPIELER))
	assert_array(schiffe.get("aufgeloest")).is_equal([QUELLE])
	assert_array(fracht.get("aufgeloest")).is_equal([QUELLE])
	assert_int(_fehler(haus)).is_equal(1)


func test_ac_b2_hook_holt_die_schiffe_api() -> void:
	var haus: Liniennetz = _haus()
	var schiffe: SchiffeApi = SchiffeFake.new()
	assert_str(_verdrahten(haus, schiffe, FrachtFake.new()).fehler()).is_empty()
	assert_object(haus._schiffe).is_same(schiffe)
	assert_bool(ApiRegister.ist_erlaubt(&"liniennetz", &"schiffe", &"SchiffeApi")).is_true()


func test_ac_b2_fehlt_die_schiffe_api_scheitert_das_register() -> void:
	var haus: Liniennetz = _haus()
	var angebot: Dictionary = {
		ApiRegister.angebot_schluessel(&"fracht", &"FrachtApi"): FrachtFake.new()}
	var register: ApiRegister = ApiRegister.new(&"liniennetz", angebot)
	haus.apis_verdrahten(register)
	assert_str(register.fehler()).contains("SchiffeApi")
