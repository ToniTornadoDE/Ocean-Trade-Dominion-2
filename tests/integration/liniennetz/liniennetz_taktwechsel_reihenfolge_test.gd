## Prüft die Reihenfolge-Freiheit beim Taktwechsel (Liniennetz Story 016, AC-45, AC-48).
## AC-B1: unbekannte Taktstufe in `abfahrten_neu` meldet einen Fehler.
extends GdUnitTestSuite

const SPIELER: int = 1
const QUELLE: int = 8388608
const STUFEN: Array[int] = [86400, 43200, 28800, 21600]
const STUFE_ALT: int = 3
const STUFE_NEU: int = 1
const T_BEREIT: int = 1794110000
const GEFAHREN: int = 1794098400
const ABFAHRT: int = 1794120000


func _haus() -> Liniennetz:
	var p: LiniennetzRegeldaten.Pruefung = LiniennetzRegeldaten.pruefen(STUFEN, 4, 12, 6, 250)
	assert_bool(p.ok()).is_true()
	var haus: Liniennetz = Liniennetz.new(KernEinstellungen.new(), p.regeldaten, WeltLeser.aus_abschnitt(WeltMini.daten()))
	haus.fehler_port_setzen(FehlerPort.new())
	haus._schiffe = load("res://tests/fixtures/liniennetz-und-takt/schiffe_api_fake.gd").new() as SchiffeApi
	var l: Linie = Linie.new(QUELLE, SPIELER, [1, 2] as Array[int], STUFE_ALT)
	l.hin.letzte_gefahren = GEFAHREN
	l.hin.letzte_abfahrt = ABFAHRT
	l.zurueck.letzte_gefahren = GEFAHREN
	l.zurueck.letzte_abfahrt = ABFAHRT
	haus.zustand().setzen(l)
	return haus


func _takt_setzen(haus: Liniennetz) -> void:
	var k: Kommando = Kommando.new()
	k.art = Liniennetz.ART_TAKT_SETZEN
	k.besitzer = SPIELER
	k.zeitstempel = T_BEREIT
	k.nutzdaten[Liniennetz.NUTZ_LINIE] = QUELLE
	k.nutzdaten[Liniennetz.NUTZ_STUFE] = STUFE_NEU
	haus.kommando_anwenden(k)


func _summe(haus: Liniennetz) -> int:
	var s: AbschnittSchreiber = AbschnittSchreiber.new()
	s.schluessel = &"liniennetz"
	s.version = haus._abschnitt.version()
	haus.abschnitt_schreiben(s)
	var e: Pruefsumme.Ergebnis = Pruefsumme.ueber_abschnitte([s] as Array[AbschnittSchreiber])
	assert_bool(e.ok).is_true()
	return e.wert


func test_ac45_reservierung_zuerst_dann_takt_dann_neue_zeiten() -> void:
	var haus: Liniennetz = _haus()
	var r: LiniennetzApi.Reservierung = haus.api().abfahrt_reservieren(QUELLE, Linie.Richtung.HIN, T_BEREIT)
	assert_int(r.t_abfahrt).is_equal(1794141600)
	_takt_setzen(haus)
	assert_int(haus.zustand().linie(QUELLE).takt_stufe).is_equal(STUFE_NEU)
	var neu: Array[int] = haus.api().abfahrten_neu(QUELLE, Linie.Richtung.HIN, 2, T_BEREIT)
	assert_array(neu).is_equal([1794141600, 1794184800])


func test_ac45_takt_vor_reservierung_ergibt_anderen_zustand() -> void:
	# Gegenprobe: die Phasenordnung (Reservierung zuerst) ist wirksam, nicht beliebig.
	var haus: Liniennetz = _haus()
	_takt_setzen(haus)
	var r: LiniennetzApi.Reservierung = haus.api().abfahrt_reservieren(QUELLE, Linie.Richtung.HIN, T_BEREIT)
	assert_int(r.t_abfahrt).is_not_equal(1794141600)


func test_ac48_richtungsreihenfolge_aendert_pruefsumme_nicht() -> void:
	var a: Liniennetz = _haus()
	var b: Liniennetz = _haus()
	var a_hin: Array[int] = a.api().abfahrten_neu(QUELLE, Linie.Richtung.HIN, 3, T_BEREIT)
	var a_zur: Array[int] = a.api().abfahrten_neu(QUELLE, Linie.Richtung.ZURUECK, 2, T_BEREIT)
	var b_zur: Array[int] = b.api().abfahrten_neu(QUELLE, Linie.Richtung.ZURUECK, 2, T_BEREIT)
	var b_hin: Array[int] = b.api().abfahrten_neu(QUELLE, Linie.Richtung.HIN, 3, T_BEREIT)
	assert_array(a_hin).is_equal(b_hin)
	assert_array(a_zur).is_equal(b_zur)
	assert_int(_summe(a)).is_equal(_summe(b))
	assert_int(a.zustand().linie(QUELLE).hin.letzte_abfahrt).is_equal(a_hin[2])


func test_acb1_unbekannte_taktstufe_meldet_fehler() -> void:
	var haus: Liniennetz = _haus()
	haus.zustand().linie(QUELLE).takt_stufe = 99
	var port: FehlerPort = FehlerPort.new()
	haus.fehler_port_setzen(port)
	var neu: Array[int] = haus.api().abfahrten_neu(QUELLE, Linie.Richtung.HIN, 2, T_BEREIT)
	assert_array(neu).is_empty()
	assert_int(port.wert()).is_equal(1)
	assert_str(String(port.erste_art())).is_equal("abfahrten_neu_takt_stufe_unbekannt")
	assert_int(haus.zustand().linie(QUELLE).hin.letzte_abfahrt).is_equal(ABFAHRT)
