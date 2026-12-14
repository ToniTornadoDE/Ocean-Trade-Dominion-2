## Prüft die Wirkung von `takt_setzen` (Liniennetz Story 014, AC-16, AC-34, AC-62 Teil Meldung,
## AC-63 Teil `takt_setzen`, AC-88).
extends GdUnitTestSuite

const SPIELER: int = 1
const ANDERER: int = 2
const LINIE: int = 8388608
const STUFEN: Array[int] = [86400, 43200, 28800, 21600]
const T_KOMMANDO: int = 1794110000


## Fake der [SchiffeApi]: hält bei `takt_geaendert` den Zustand der Linie fest, den der Empfänger sieht.
class SchiffeFake extends "res://tests/fixtures/liniennetz-und-takt/schiffe_api_fake.gd":
	var zustand: LiniennetzZustand = null
	var stufe_bei_meldung: int = -1
	var hin_bei_meldung: int = -1
	var zurueck_bei_meldung: int = -1
	var takt_seit_bei_meldung: int = -1

	func takt_geaendert(linie: int) -> void:
		super.takt_geaendert(linie)
		var l: Linie = zustand.linie(linie)
		stufe_bei_meldung = l.takt_stufe
		hin_bei_meldung = l.hin.abstaende.size()
		zurueck_bei_meldung = l.zurueck.abstaende.size()
		takt_seit_bei_meldung = l.takt_seit


class Aufbau extends RefCounted:
	var zustand: LiniennetzZustand = LiniennetzZustand.new()
	var wirkung: TaktSetzenWirkung = null
	var schiffe: SchiffeFake = SchiffeFake.new()


func _regeln() -> LiniennetzRegeldaten:
	var p: LiniennetzRegeldaten.Pruefung = LiniennetzRegeldaten.pruefen(STUFEN, 4, 12, 6, 250)
	assert_bool(p.ok()).is_true()
	return p.regeldaten


func _bauen(stufe: int) -> Aufbau:
	var a: Aufbau = Aufbau.new()
	a.wirkung = TaktSetzenWirkung.new(TaktSetzenPruefung.new(_regeln()))
	a.schiffe.zustand = a.zustand
	a.zustand.setzen(Linie.new(LINIE, SPIELER, [1, 2] as Array[int], stufe))
	return a


func _setzen(a: Aufbau, stufe: int, besitzer: int = SPIELER, linie: int = LINIE) -> StringName:
	return a.wirkung.anwenden(a.zustand, a.schiffe, linie, besitzer, stufe, T_KOMMANDO)


func _haus(a: Aufbau) -> Liniennetz:
	var haus: Liniennetz = Liniennetz.new(KernEinstellungen.new(), _regeln(), WeltLeser.aus_abschnitt(WeltMini.daten()))
	haus.fehler_port_setzen(FehlerPort.new())
	haus.zustand().setzen(a.zustand.linie(LINIE))
	return haus


func test_ac16_stufe_gesetzt_fenster_leer_letzte_abfahrt_bleibt() -> void:
	var a: Aufbau = _bauen(3)
	var l: Linie = a.zustand.linie(LINIE)
	l.hin.letzte_abfahrt = 1794100000
	l.hin.abstaende.append_array([21600, 21600])
	l.zurueck.abstaende.append_array([21600] as Array[int])
	l.hin.letzte_gefahren = 1794090000
	assert_str(_setzen(a, 1)).is_empty()
	assert_int(l.takt_stufe).is_equal(1)
	assert_array(l.hin.abstaende).is_empty()
	assert_array(l.zurueck.abstaende).is_empty()
	assert_int(l.hin.letzte_abfahrt).is_equal(1794100000)
	assert_int(l.hin.letzte_gefahren).is_equal(1794090000)
	assert_int(l.takt_seit).is_equal(T_KOMMANDO)
	var haus: Liniennetz = _haus(a)
	var r: LiniennetzApi.Reservierung = haus.api().abfahrt_reservieren(LINIE, Linie.Richtung.HIN, 1794110000)
	assert_int(r.t_abfahrt).is_equal(1794143200)


func test_ac34_takt_geaendert_genau_einmal_und_nichts_geplant() -> void:
	var a: Aufbau = _bauen(3)
	var l: Linie = a.zustand.linie(LINIE)
	l.zaehler_abfahrt = 9
	_setzen(a, 1)
	assert_array(a.schiffe.takt_gemeldet).is_equal([LINIE])
	assert_int(l.zaehler_abfahrt).is_equal(9)
	assert_int(l.hin.letzte_abfahrt).is_equal(Linie.KEINE)
	assert_int(l.zurueck.letzte_abfahrt).is_equal(Linie.KEINE)


func test_ac34_wirkung_hat_keine_eingriffs_id() -> void:
	var l: Linie = Linie.new()
	for eigenschaft: Dictionary in l.get_property_list():
		assert_bool(str(eigenschaft["name"]).contains("eingriff")).is_false()


func test_ac62_zustand_ist_vor_der_meldung_geaendert() -> void:
	var a: Aufbau = _bauen(3)
	var l: Linie = a.zustand.linie(LINIE)
	l.hin.abstaende.append(21600)
	l.zurueck.abstaende.append(21600)
	_setzen(a, 1)
	assert_int(a.schiffe.stufe_bei_meldung).is_equal(1)
	assert_int(a.schiffe.hin_bei_meldung).is_equal(0)
	assert_int(a.schiffe.zurueck_bei_meldung).is_equal(0)
	assert_int(a.schiffe.takt_seit_bei_meldung).is_equal(T_KOMMANDO)


func test_ac63_abgelehnt_keine_meldung_kein_zustand() -> void:
	var a: Aufbau = _bauen(3)
	var l: Linie = a.zustand.linie(LINIE)
	l.hin.abstaende.append(21600)
	assert_str(_setzen(a, 3)).is_equal(TaktSetzenPruefung.GRUND_TAKT_UNVERAENDERT)
	assert_str(_setzen(a, 9)).is_equal(TaktSetzenPruefung.GRUND_TAKT_UNGUELTIG)
	assert_str(_setzen(a, 1, ANDERER)).is_equal(TaktSetzenPruefung.GRUND_NICHT_BESITZER)
	assert_str(_setzen(a, 1, SPIELER, LINIE + 1)).is_equal(TaktSetzenPruefung.GRUND_LINIE_UNBEKANNT)
	l.status = Linie.Status.AUFGELOEST
	assert_str(_setzen(a, 1)).is_equal(TaktSetzenPruefung.GRUND_LINIE_AUFGELOEST)
	assert_array(a.schiffe.takt_gemeldet).is_empty()
	assert_int(l.takt_stufe).is_equal(3)
	assert_array(l.hin.abstaende).is_equal([21600])
	assert_int(l.takt_seit).is_equal(Linie.KEINE)


func test_nicht_verdrahtet_setzt_trotzdem() -> void:
	var a: Aufbau = _bauen(3)
	assert_str(a.wirkung.anwenden(a.zustand, null, LINIE, SPIELER, 1, T_KOMMANDO)).is_empty()
	assert_int(a.zustand.linie(LINIE).takt_stufe).is_equal(1)


func test_ac88_abfahrt_nach_dem_kommando_zaehlt_nicht_mit_der_vorigen_vor_takt_seit() -> void:
	var a: Aufbau = _bauen(1)
	a.zustand.linie(LINIE).hin.letzte_gefahren = 1794038000
	_setzen(a, 3)
	var haus: Liniennetz = _haus(a)
	var l: Linie = haus.zustand().linie(LINIE)
	assert_int(l.takt_seit).is_equal(1794110000)
	haus.api().abfahrt_erfolgt(LINIE, Linie.Richtung.HIN, 1794110001)
	assert_array(l.hin.abstaende).is_empty()
	assert_int(l.hin.letzte_gefahren).is_equal(1794110001)
	haus.api().abfahrt_erfolgt(LINIE, Linie.Richtung.HIN, 1794131601)
	assert_array(l.hin.abstaende).is_equal([21600])


func test_ac88_abfahrt_in_der_kommandosekunde_zaehlt() -> void:
	var a: Aufbau = _bauen(1)
	a.zustand.linie(LINIE).hin.letzte_gefahren = 1794038000
	_setzen(a, 3)
	var haus: Liniennetz = _haus(a)
	var l: Linie = haus.zustand().linie(LINIE)
	haus.api().abfahrt_erfolgt(LINIE, Linie.Richtung.HIN, 1794110000)
	assert_array(l.hin.abstaende).is_empty()
	haus.api().abfahrt_erfolgt(LINIE, Linie.Richtung.HIN, 1794131600)
	assert_array(l.hin.abstaende).is_equal([21600])
	assert_int(haus._fehler_port.wert()).is_equal(0)


func test_ab1_kommando_anwenden_ruft_die_wirkung_mit_kommandosekunde() -> void:
	var a: Aufbau = _bauen(3)
	var haus: Liniennetz = _haus(a)
	var schiffe: SchiffeFake = SchiffeFake.new()
	schiffe.zustand = haus.zustand()
	var angebot: Dictionary = {ApiRegister.angebot_schluessel(&"schiffe", &"SchiffeApi"): schiffe,
			ApiRegister.angebot_schluessel(&"fracht", &"FrachtApi"): load("res://tests/fixtures/liniennetz-und-takt/fracht_api_fake.gd").new()}
	haus.apis_verdrahten(ApiRegister.new(&"liniennetz", angebot))
	var l: Linie = haus.zustand().linie(LINIE)
	l.hin.abstaende.append(21600)
	l.zurueck.abstaende.append(21600)
	var k: Kommando = Kommando.new()
	k.art = Liniennetz.ART_TAKT_SETZEN
	k.besitzer = SPIELER
	k.zeitstempel = T_KOMMANDO
	k.eingriff_id = 9
	k.nutzdaten[Liniennetz.NUTZ_LINIE] = LINIE
	k.nutzdaten[Liniennetz.NUTZ_STUFE] = 1
	haus.kommando_anwenden(k)
	assert_array(schiffe.takt_gemeldet).is_equal([LINIE])
	assert_int(l.takt_stufe).is_equal(1)
	assert_array(l.hin.abstaende).is_empty()
	assert_array(l.zurueck.abstaende).is_empty()
	assert_int(l.takt_seit).is_equal(T_KOMMANDO)
	assert_int(schiffe.stufe_bei_meldung).is_equal(1)
	assert_int(schiffe.hin_bei_meldung).is_equal(0)
	haus.kommando_anwenden(k)
	assert_array(schiffe.takt_gemeldet).is_equal([LINIE])
