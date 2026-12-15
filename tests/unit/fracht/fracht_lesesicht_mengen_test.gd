## Prüft die Lesesicht `FrachtLesesicht`, Teil Mengen und Ablieferungen (Fracht Story 022; GDD Regel 14, AC-41 erster
## Teil; TR-fracht-009). Die Anmeldung beim `LesesichtRegister` ist offen (ADR-0005 §3, §8): die Sicht kommt über
## [method Fracht.lesesicht].
extends GdUnitTestSuite

const T0: int = 1794096000

var _fracht: Fracht


func before_test() -> void:
	_fracht = Fracht.new(KernEinstellungen.new(), RegeldatenR0.regeldaten())
	_fracht.fehler_port_setzen(FehlerPort.new())


# AC-41 Aufbau: Hafen 2 mit Welt-Ladung nach 3, 1, 5 und einer Ladung von Besitzer 2 nach 3; Besitzer 1 lieferte 120.
func _ac41_aufbau() -> void:
	var z: FrachtZustand = _fracht.zustand()
	z.ladung_anlegen(2, 3, 40, 0, 2, T0 - 100)
	z.ladung_anlegen(2, 1, 20, 0, 2, T0 - 100)
	z.ladung_anlegen(2, 5, 30, 0, 2, T0 - 100)
	z.ladung_anlegen(2, 3, 50, 2, 2, T0 - 100)
	z.abgeliefert_gesamt_setzen(1, 120)
	z.abgeliefert_heute_setzen(1, 3, 70)


func _abschnitt() -> Array:
	var schreiber: AbschnittSchreiber = AbschnittSchreiber.new()
	_fracht.abschnitt_schreiben(schreiber)
	return schreiber.werte()


# AC-41 (Mengen)
func test_ac41_mengen_gesamt_welt_besitzer_und_je_ziel() -> void:
	_ac41_aufbau()
	var sicht: FrachtLesesicht = _fracht.lesesicht_aufbauen(T0)
	assert_int(sicht.wartend_gesamt(2)).is_equal(140)
	assert_int(sicht.wartend_welt(2)).is_equal(90)
	assert_int(sicht.wartend_besitzer(2, 2)).is_equal(50)
	var je_ziel: Dictionary[int, int] = sicht.wartend_je_ziel(2)
	assert_dict(je_ziel).is_equal({3: 90, 1: 20, 5: 30})
	assert_int(sicht.abgeliefert_gesamt(1)).is_equal(120)
	assert_int(sicht.abgeliefert_heute(1, 3)).is_equal(70)
	assert_int(sicht.gueltig_ab_s).is_equal(T0)
	assert_int(sicht.snapshot_id).is_equal(-1)


func test_unbekannter_hafen_und_besitzer_liefern_null() -> void:
	_ac41_aufbau()
	var sicht: FrachtLesesicht = _fracht.lesesicht_aufbauen(T0)
	assert_int(sicht.wartend_gesamt(9)).is_equal(0)
	assert_int(sicht.wartend_besitzer(2, 7)).is_equal(0)
	assert_int(sicht.abgeliefert_gesamt(5)).is_equal(0)
	assert_int(sicht.abgeliefert_heute(1, 9)).is_equal(0)
	assert_dict(sicht.wartend_je_ziel(9)).is_empty()


func test_fahrende_ladung_zaehlt_nicht_als_wartend() -> void:
	_ac41_aufbau()
	_fracht.zustand().ladung_anlegen(2, 3, 99, 1, 0, T0)
	var sicht: FrachtLesesicht = _fracht.lesesicht_aufbauen(T0)
	assert_int(sicht.wartend_gesamt(2)).is_equal(140)
	assert_array(sicht.haefen()).is_equal([2])


# Zweiter AC: Schreibversuch in eine Rückgabe ändert P und Zähler nicht; zwei Lesungen sind gleich.
func test_schreibversuch_in_rueckgabe_aendert_zustand_nicht() -> void:
	_ac41_aufbau()
	var vorher: Array = _abschnitt()
	var sicht: FrachtLesesicht = _fracht.lesesicht_aufbauen(T0)
	var je_ziel: Dictionary[int, int] = sicht.wartend_je_ziel(2)
	je_ziel[3] = 1
	je_ziel[77] = 5
	var je_besitzer: Dictionary[int, int] = sicht.wartend_je_besitzer(2)
	je_besitzer[2] = 0
	var heute: Dictionary[int, int] = sicht.abgeliefert_heute_je_ziel(1)
	heute[3] = 0
	var haefen: Array[int] = sicht.haefen()
	haefen.clear()
	assert_int(sicht.wartend_je_ziel(2)[3]).is_equal(90)
	assert_int(sicht.wartend_besitzer(2, 2)).is_equal(50)
	assert_int(sicht.abgeliefert_heute(1, 3)).is_equal(70)
	assert_array(sicht.haefen()).is_equal([2])
	assert_bool(_abschnitt() == vorher).is_true()
	assert_int(_fracht.zustand().abgeliefert_gesamt(1)).is_equal(120)


func test_zwei_lesungen_am_selben_stand_sind_gleich() -> void:
	_ac41_aufbau()
	var a: FrachtLesesicht = _fracht.lesesicht_aufbauen(T0)
	var b: FrachtLesesicht = _fracht.lesesicht_aufbauen(T0)
	assert_dict(a.wartend_je_ziel(2)).is_equal(b.wartend_je_ziel(2))
	assert_dict(a.wartend_je_besitzer(2)).is_equal(b.wartend_je_besitzer(2))
	assert_int(a.wartend_gesamt(2)).is_equal(b.wartend_gesamt(2))
	assert_int(a.abgeliefert_gesamt(1)).is_equal(b.abgeliefert_gesamt(1))


# Die Sicht ist ein Abzug: ein späteres Buchen verändert eine schon gebaute Sicht nicht.
func test_sicht_ist_ein_abzug_und_haelt_keine_zustandsreferenz() -> void:
	_ac41_aufbau()
	var sicht: FrachtLesesicht = _fracht.lesesicht_aufbauen(T0)
	_fracht.zustand().abgeliefert_buchen(1, 3, 10)
	_fracht.zustand().ladung_anlegen(2, 3, 5, 0, 2, T0)
	assert_int(sicht.abgeliefert_gesamt(1)).is_equal(120)
	assert_int(sicht.wartend_gesamt(2)).is_equal(140)
	assert_int(_fracht.lesesicht_aufbauen(T0).wartend_gesamt(2)).is_equal(145)
