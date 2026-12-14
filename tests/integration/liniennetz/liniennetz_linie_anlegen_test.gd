## Prüft die Wirkung von `linie_anlegen` (Liniennetz Story 007, AC-1, AC-2, AC-36, ADR-0005 §4 und §6).
extends GdUnitTestSuite

const SPIELER: int = 1
const KI: int = 2
const T_JETZT: int = 1794090000


const FrachtFake: GDScript = preload("res://tests/fixtures/liniennetz-und-takt/fracht_api_fake.gd")
const SchiffeFake: GDScript = preload("res://tests/fixtures/liniennetz-und-takt/schiffe_api_fake.gd")


class Aufbau extends RefCounted:
	var haus: Liniennetz
	var melder: FrachtFake
	var fehler: FehlerPort
	var besitz: Besitz


func _bauen() -> Aufbau:
	var regeln: LiniennetzRegeldaten.Pruefung = LiniennetzRegeldaten.pruefen(
			[86400, 43200, 28800, 21600] as Array[int], 4, 12, 6, 250)
	assert_bool(regeln.ok()).is_true()
	var daten: Dictionary = WeltMini.daten()
	var haefen: Array = (daten["haefen"] as Array).duplicate()
	for i: int in [5, 6]:
		haefen.append({"id": str(i), "name_key": "hafen.t%d" % i, "region_id": "1", "start_kais": "1"})
	daten["haefen"] = haefen
	var a: Aufbau = Aufbau.new()
	a.haus = Liniennetz.new(KernEinstellungen.new(), regeln.regeldaten, WeltLeser.aus_abschnitt(daten))
	a.melder = FrachtFake.new()
	a.melder.zustand = a.haus.zustand()
	_verdrahten(a.haus, a.melder)
	a.fehler = FehlerPort.new()
	a.haus.fehler_port_setzen(a.fehler)
	a.besitz = Besitz.new()
	return a


# Verdrahtet wie der Kern: ein Register des Aufrufers `liniennetz` mit dem Fake als FrachtApi.
func _verdrahten(haus: Liniennetz, fracht: FrachtApi) -> ApiRegister:
	var angebot: Dictionary = {
		ApiRegister.angebot_schluessel(&"fracht", &"FrachtApi"): fracht,
		ApiRegister.angebot_schluessel(&"schiffe", &"SchiffeApi"): SchiffeFake.new()}
	var register: ApiRegister = ApiRegister.new(&"liniennetz", angebot)
	haus.apis_verdrahten(register)
	assert_str(register.fehler()).is_empty()
	return register


func _ids(werte: Array) -> Array[int]:
	var ergebnis: Array[int] = []
	for w: int in werte:
		ergebnis.append(w)
	return ergebnis


# Schritte des Kerns: prüfen, `quelle` vergeben, anwenden.
func _anlegen(a: Aufbau, besitzer: int, bereich: int, folge: Array[int], stufe: int) -> int:
	assert_bool(a.haus.api().linie_anlegen_pruefen(besitzer, folge, stufe).angenommen).is_true()
	var quelle: int = a.besitz.stammobjekt_vergeben(besitzer, bereich, Fehlerzaehler.new())
	a.haus.api().linie_anlegen(quelle, besitzer, folge, stufe, T_JETZT)
	return quelle


func test_ac1_neue_linie_hat_die_startwerte() -> void:
	var a: Aufbau = _bauen()
	var eingabe: Array[int] = _ids([1, 2, 3])
	var quelle: int = _anlegen(a, SPIELER, Kennungen.BEREICH_SPIELER, eingabe, 3)
	assert_int(quelle).is_equal(8388608)
	assert_int(a.haus.zustand().anzahl()).is_equal(1)
	var l: Linie = a.haus.zustand().linie(quelle)
	assert_int(l.besitzer).is_equal(SPIELER)
	assert_array(l.haefen).is_equal([1, 2, 3])
	assert_int(l.takt_stufe).is_equal(3)
	assert_int(l.status).is_equal(Linie.Status.AKTIV)
	assert_int(l.takt_seit).is_equal(-1)
	for r: Linie.Richtung in [Linie.Richtung.HIN, Linie.Richtung.ZURUECK]:
		assert_int(l.richtung(r).letzte_abfahrt).is_equal(-1)
		assert_int(l.richtung(r).letzte_gefahren).is_equal(-1)
		assert_array(l.richtung(r).abstaende).is_empty()
	assert_int(l.zaehler_abfahrt).is_equal(0)
	assert_int(a.fehler.wert()).is_equal(0)


func test_ac1_linie_enthaelt_keine_eingriffs_id() -> void:
	var a: Aufbau = _bauen()
	_anlegen(a, SPIELER, Kennungen.BEREICH_SPIELER, _ids([1, 2, 3]), 3)
	var l: Linie = a.haus.zustand().linien()[0]
	for eigenschaft: Dictionary in l.get_property_list():
		assert_bool(str(eigenschaft["name"]).contains("eingriff")).is_false()


func test_haefen_werden_kopiert() -> void:
	var a: Aufbau = _bauen()
	var eingabe: Array[int] = _ids([1, 2, 3])
	var quelle: int = _anlegen(a, SPIELER, Kennungen.BEREICH_SPIELER, eingabe, 3)
	eingabe.append(4)
	eingabe[0] = 9
	assert_array(a.haus.zustand().linie(quelle).haefen).is_equal([1, 2, 3])


func test_ac2_zweite_linie_und_ki_linie_bekommen_ihre_quelle() -> void:
	var a: Aufbau = _bauen()
	_anlegen(a, SPIELER, Kennungen.BEREICH_SPIELER, _ids([1, 2, 3]), 3)
	assert_int(_anlegen(a, SPIELER, Kennungen.BEREICH_SPIELER, _ids([4, 5]), 1)).is_equal(8388609)
	assert_int(_anlegen(a, KI, Kennungen.BEREICH_ANDERE, _ids([1, 2]), 0)).is_equal(20971520)
	assert_int(a.haus.zustand().anzahl()).is_equal(3)


func test_ac36_aufgeloeste_folge_darf_neu_angelegt_werden() -> void:
	var a: Aufbau = _bauen()
	var alt: int = _anlegen(a, SPIELER, Kennungen.BEREICH_SPIELER, _ids([1, 2, 3]), 3)
	a.haus.zustand().linie(alt).status = Linie.Status.AUFGELOEST
	var neu: int = _anlegen(a, SPIELER, Kennungen.BEREICH_SPIELER, _ids([1, 2, 3]), 3)
	assert_int(neu).is_not_equal(alt)
	assert_int(a.haus.zustand().linie(neu).status).is_equal(Linie.Status.AKTIV)
	assert_int(a.haus.zustand().anzahl()).is_equal(2)


func test_meldung_genau_einmal_nach_dem_anlegen() -> void:
	var a: Aufbau = _bauen()
	var quelle: int = _anlegen(a, SPIELER, Kennungen.BEREICH_SPIELER, _ids([1, 2, 3]), 3)
	assert_array(a.melder.gemeldet).is_equal([quelle])
	assert_bool(a.melder.sah_linie).is_true()


func test_gescheiterte_pruefung_wirkt_nicht_und_meldet_fehlaufruf() -> void:
	var a: Aufbau = _bauen()
	a.haus.api().linie_anlegen(8388608, SPIELER, _ids([1, 1]), 3, T_JETZT)
	assert_int(a.haus.zustand().anzahl()).is_equal(0)
	assert_array(a.melder.gemeldet).is_empty()
	assert_int(a.fehler.wert()).is_equal(1)


func test_fremde_oder_doppelte_quelle_wirkt_nicht() -> void:
	var a: Aufbau = _bauen()
	var quelle: int = _anlegen(a, SPIELER, Kennungen.BEREICH_SPIELER, _ids([1, 2, 3]), 3)
	a.haus.api().linie_anlegen(20971520, SPIELER, _ids([4, 5]), 1, T_JETZT)
	a.haus.api().linie_anlegen(quelle, SPIELER, _ids([4, 5]), 1, T_JETZT)
	assert_int(a.haus.zustand().anzahl()).is_equal(1)
	assert_array(a.melder.gemeldet).is_equal([quelle])
	assert_int(a.fehler.wert()).is_equal(2)


func test_fork_kopie_meldet_nach_verdrahten_genau_einmal() -> void:
	var a: Aufbau = _bauen()
	var kopie: Liniennetz = a.haus.kopieren() as Liniennetz
	var fork_melder: FrachtFake = FrachtFake.new()
	fork_melder.zustand = kopie.zustand()
	_verdrahten(kopie, fork_melder)
	kopie.fehler_port_setzen(FehlerPort.new())
	var folge: Array[int] = _ids([1, 2, 3])
	var quelle: int = a.besitz.stammobjekt_vergeben(SPIELER, Kennungen.BEREICH_SPIELER, Fehlerzaehler.new())
	kopie.api().linie_anlegen(quelle, SPIELER, folge, 3, T_JETZT)
	assert_array(fork_melder.gemeldet).is_equal([quelle])
	assert_array(a.melder.gemeldet).is_empty()
	assert_int(a.haus.zustand().anzahl()).is_equal(0)


func test_ohne_verdrahtung_wirkt_das_anlegen() -> void:
	var a: Aufbau = _bauen()
	a.haus = Liniennetz.new(KernEinstellungen.new(), a.haus._regeldaten, a.haus._welt)
	a.haus.fehler_port_setzen(a.fehler)
	_anlegen(a, SPIELER, Kennungen.BEREICH_SPIELER, _ids([1, 2, 3]), 3)
	assert_int(a.haus.zustand().anzahl()).is_equal(1)


func test_pruefen_bleibt_wirkungsfrei() -> void:
	var a: Aufbau = _bauen()
	var vorher: int = a.besitz.naechste_laufnummer(SPIELER, Kennungen.BEREICH_SPIELER)
	a.haus.api().linie_anlegen_pruefen(SPIELER, _ids([1, 2, 3]), 3)
	assert_int(a.haus.zustand().anzahl()).is_equal(0)
	assert_array(a.melder.gemeldet).is_empty()
	assert_int(a.besitz.naechste_laufnummer(SPIELER, Kennungen.BEREICH_SPIELER)).is_equal(vorher)
