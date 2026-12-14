## Prüft die Teilprüfung `kais_setzen_pruefen` (Engpass Story 011; GDD Regel 6, AC-28 Teil
## `kais_setzen`, AC-B1: Parameter `besitzer`).
extends GdUnitTestSuite

const BESITZER: int = 1


# Abschnitt `welt` mit Hafen 5 (2 Kais) und Hafen 1 bis 4 (1 Kai); `start_kais` als Text (ADR-0004 §2).
func _welt() -> WeltLeser:
	var daten: Dictionary = WeltMini.daten()
	var haefen: Array = []
	for id: int in [1, 2, 3, 4, 5]:
		haefen.append({
			"id": str(id), "name_key": "hafen.test_%d" % id, "region_id": "1",
			"start_kais": "2" if id == 5 else "1",
		})
	daten["haefen"] = haefen
	daten["distanzen"] = []
	return WeltLeser.aus_abschnitt(daten)


func _haus() -> Engpass:
	var haus: Engpass = Engpass.new(KernEinstellungen.new(), null, _welt())
	haus.kais_max_setzen(4)
	return haus


func _grund(haus: Engpass, hafen: int, zahl: int, besitzer: int = BESITZER) -> StringName:
	return haus.api().kais_setzen_pruefen(besitzer, hafen, zahl).grund


func _stand(haus: Engpass) -> Array:
	var s: AbschnittSchreiber = AbschnittSchreiber.new()
	haus.abschnitt_schreiben(s)
	return s.werte()


# AC-28 (Teil kais_setzen): Reihenfolge der Gründe bei Hafen 5 mit 2 Kais.
func test_ac28_tabelle_gruende_und_annahme() -> void:
	var haus: Engpass = _haus()
	assert_that(_grund(haus, 99, 2)).is_equal(&"hafen_unbekannt")
	assert_that(_grund(haus, 99, 0)).is_equal(&"hafen_unbekannt")
	assert_that(_grund(haus, 5, 0)).is_equal(&"kais_ungueltig")
	assert_that(_grund(haus, 5, 5)).is_equal(&"kais_ungueltig")
	assert_that(_grund(haus, 5, 2)).is_equal(&"kais_unveraendert")
	var e: PruefErgebnis = haus.api().kais_setzen_pruefen(BESITZER, 5, 4)
	assert_bool(e.angenommen).is_true()
	assert_that(e.grund).is_equal(&"")


# AC-28: mit 4 Kais und kais_max 3 ist (5, 4) ungültig.
func test_ac28_kais_max_3_lehnt_vier_ab() -> void:
	var haus: Engpass = _haus()
	haus.kais_max_setzen(3)
	var p: EngpassZustand.EngpassPaar = EngpassZustand.EngpassPaar.new()
	p.kais = 4
	haus.zustand().paar_setzen(BESITZER, 5, p)
	assert_that(_grund(haus, 5, 4)).is_equal(&"kais_ungueltig")
	assert_that(_grund(haus, 5, 3)).is_equal(&"")
	assert_bool(haus.api().kais_setzen_pruefen(BESITZER, 5, 3).angenommen).is_true()


# Zwei Verstöße: der zuerst genannte Grund gilt (Hafen vor Zahl, Zahl vor unverändert).
func test_zwei_verstoesse_erster_grund() -> void:
	var haus: Engpass = _haus()
	assert_that(_grund(haus, 99, 99)).is_equal(&"hafen_unbekannt")
	assert_that(_grund(haus, 99, 2)).is_equal(&"hafen_unbekannt")
	# Zahl 0 und Besitzer ohne Kais: kais_ungueltig vor kais_unveraendert.
	assert_that(_grund(haus, 5, 0, 0)).is_equal(&"kais_ungueltig")


# AC-B1: die Kaizahl gehört dem Besitzer; `kais_unveraendert` gilt nur für dessen Zahl.
func test_besitzer_bestimmt_aktuelle_zahl() -> void:
	var haus: Engpass = _haus()
	var p: EngpassZustand.EngpassPaar = EngpassZustand.EngpassPaar.new()
	p.kais = 3
	haus.zustand().paar_setzen(2, 5, p)
	assert_that(_grund(haus, 5, 3, 2)).is_equal(&"kais_unveraendert")
	assert_that(_grund(haus, 5, 3, 1)).is_equal(&"")
	assert_that(_grund(haus, 5, 2, 1)).is_equal(&"kais_unveraendert")
	assert_that(_grund(haus, 5, 2, 2)).is_equal(&"")


# Besitzer außerhalb 1 bis 255 hat keine Kais: kein Kauf möglich, Grund kais_ungueltig.
func test_besitzer_ausserhalb_bereich_kais_ungueltig() -> void:
	var haus: Engpass = _haus()
	for besitzer: int in [0, 256, -1]:
		assert_that(_grund(haus, 5, 3, besitzer)).is_equal(&"kais_ungueltig")


# Wirkungsfrei: P, Paare, Besitzer und E vor und nach jedem Aufruf gleich.
func test_pruefung_wirkungsfrei() -> void:
	var haus: Engpass = _haus()
	var p: EngpassZustand.EngpassPaar = EngpassZustand.EngpassPaar.new()
	p.belegt = 1
	haus.zustand().paar_setzen(1, 3, p)
	var e_zaehler: Fehlerzaehler = Fehlerzaehler.new()
	haus.fehler_port_setzen(FehlerPort.new(e_zaehler))
	var vorher: Array = _stand(haus)
	var anzahl_paare: int = haus.zustand().paar_anzahl()
	for besitzer: int in [0, 1, 2, 256]:
		for hafen: int in [1, 3, 5, 99]:
			for zahl: int in [-1, 0, 1, 2, 4, 5]:
				haus.api().kais_setzen_pruefen(besitzer, hafen, zahl)
	assert_array(_stand(haus)).is_equal(vorher)
	assert_int(haus.zustand().paar_anzahl()).is_equal(anzahl_paare)
	assert_int(e_zaehler.wert).is_equal(0)
	assert_int(haus.fehlerzaehler()).is_equal(0)


# kais_max überlebt die Fork-Kopie.
func test_kais_max_in_kopie() -> void:
	var haus: Engpass = _haus()
	haus.kais_max_setzen(3)
	var kopie: Engpass = haus.kopieren() as Engpass
	assert_that(kopie.api().kais_setzen_pruefen(BESITZER, 5, 4).grund).is_equal(&"kais_ungueltig")
