## Prüfung der Regeldaten von Investitionen und Netzstile (Story investitionen/002, GDD Formulas „Startwerte“ und
## „Wertebereiche beim Laden der Regeldaten“, AC-3 und AC-4, ADR-0004 Abschnitt 2 und 5). Reine Funktionen auf Ganzzahlen,
## kein Dateizugriff: Die Welt- und Liniennetz-Werte der Kreuzprüfungen kommen als Zahlen herein.
extends GdUnitTestSuite

const IN0: Dictionary = {
	&"linie_preis": 2000000, &"kai_preis": 3000000, &"region_basis": 6000000, &"region_faktor_pm": 1800,
	&"start_takt_stufe": 0, &"stil_min_linien": 4, &"stil_min_haefen": 4, &"stil_direkt_max_pm": 400,
	&"stil_hub_min_pm": 650, &"kais_max": 4, &"startladung_teu": 0,
}
const ZEHN_HOCH_12: int = 1000000000000


# Prüft IN0 mit den geänderten Werten; 6 Regionen, alle Häfen start_kais 1, vier Taktstufen, linien_max 12.
func _pruefen(aenderung: Dictionary, start_kais: Array[int] = [1, 1, 1, 1]) -> InvestitionenRegeldaten.Pruefung:
	var w: Dictionary = IN0.duplicate()
	for name: StringName in aenderung:
		w[name] = aenderung[name]
	return InvestitionenRegeldaten.pruefen(w, 6, start_kais, 4, 12, 120)


func _abschnitt(aenderung: Dictionary) -> Dictionary:
	var a: Dictionary = {}
	for name: StringName in IN0:
		a[String(name)] = str(aenderung.get(name, IN0[name]))
	return a


func _angenommen(aenderung: Dictionary, start_kais: Array[int] = [1, 1, 1, 1]) -> void:
	var p: InvestitionenRegeldaten.Pruefung = _pruefen(aenderung, start_kais)
	assert_array(p.fehler).is_empty()
	assert_object(p.regeldaten).is_not_null()


func _abgelehnt(aenderung: Dictionary, feld: StringName, start_kais: Array[int] = [1, 1, 1, 1]) -> void:
	var p: InvestitionenRegeldaten.Pruefung = _pruefen(aenderung, start_kais)
	assert_array(p.fehler).contains([feld])
	assert_object(p.regeldaten).is_null()


func test_in0_wird_angenommen_und_getter_liefern_die_startwerte() -> void:
	var p: InvestitionenRegeldaten.Pruefung = _pruefen({})
	assert_bool(p.ok()).is_true()
	var r: InvestitionenRegeldaten = p.regeldaten
	assert_int(r.linie_preis()).is_equal(2000000)
	assert_int(r.kai_preis()).is_equal(3000000)
	assert_int(r.region_basis()).is_equal(6000000)
	assert_int(r.region_faktor_pm()).is_equal(1800)
	assert_int(r.start_takt_stufe()).is_equal(0)
	assert_int(r.stil_min_linien()).is_equal(4)
	assert_int(r.stil_min_haefen()).is_equal(4)
	assert_int(r.stil_direkt_max_pm()).is_equal(400)
	assert_int(r.stil_hub_min_pm()).is_equal(650)
	assert_int(r.kais_max()).is_equal(4)


# AC-4: Preise 1 bis 10^12.
func test_linie_preis_grenzen() -> void:
	_angenommen({&"linie_preis": 1})
	_angenommen({&"linie_preis": ZEHN_HOCH_12})
	_abgelehnt({&"linie_preis": 0}, &"linie_preis")
	_abgelehnt({&"linie_preis": ZEHN_HOCH_12 + 1}, &"linie_preis")


func test_kai_preis_grenzen_mit_kais_max_4() -> void:
	_angenommen({&"kai_preis": 1})
	_angenommen({&"kai_preis": ZEHN_HOCH_12})
	_abgelehnt({&"kai_preis": 0}, &"kai_preis")
	_abgelehnt({&"kai_preis": ZEHN_HOCH_12 + 1}, &"kai_preis")


func test_region_basis_grenzen() -> void:
	_angenommen({&"region_basis": 1, &"region_faktor_pm": 1500})
	_angenommen({&"region_basis": ZEHN_HOCH_12, &"region_faktor_pm": 1001})
	_abgelehnt({&"region_basis": 0}, &"region_basis")
	_abgelehnt({&"region_basis": ZEHN_HOCH_12 + 1, &"region_faktor_pm": 1001}, &"region_basis")


func test_region_faktor_grenzen() -> void:
	_angenommen({&"region_faktor_pm": 1001})
	_angenommen({&"region_faktor_pm": 3000, &"region_basis": 1000000})
	_abgelehnt({&"region_faktor_pm": 1000}, &"region_faktor_pm")
	_abgelehnt({&"region_faktor_pm": 3001}, &"region_faktor_pm")


# AC-4: Rundungsprüfung region_basis · (faktor − 1000) >= 500.
func test_rundungspruefung() -> void:
	_angenommen({&"region_basis": 1, &"region_faktor_pm": 1500})
	_angenommen({&"region_basis": 500, &"region_faktor_pm": 1001})
	_abgelehnt({&"region_basis": 1, &"region_faktor_pm": 1499}, &"kreuz.region_rundung")
	_abgelehnt({&"region_basis": 499, &"region_faktor_pm": 1001}, &"kreuz.region_rundung")


# AC-3: 6 Regionen, Faktor 3000: region_preis(5) = 81 · basis; Grenze 10^13.
func test_region_preis_grenze_bei_faktor_3000() -> void:
	var p: InvestitionenRegeldaten.Pruefung = _pruefen({&"region_basis": 123456790123, &"region_faktor_pm": 3000})
	assert_array(p.fehler).is_empty()
	assert_int(81 * 123456790123).is_equal(9999999999963)
	var q: InvestitionenRegeldaten.Pruefung = _pruefen({&"region_basis": 123456790124, &"region_faktor_pm": 3000})
	assert_array(q.fehler).contains([&"kreuz.region_preis"])
	assert_object(q.regeldaten).is_null()


func test_region_preis_der_startwerte_ist_unter_der_grenze() -> void:
	assert_int(InvestitionenRegeldaten.region_preis_pruefwert(6000000, 1800, 6)).is_equal(62985600)


func test_region_preis_pruefwert_bricht_ab_statt_zu_ueberlaufen() -> void:
	# Zwischenprodukt höchstens 10^13 · 3000; darüber meldet die Funktion Überschreitung mit -1.
	assert_int(InvestitionenRegeldaten.region_preis_pruefwert(ZEHN_HOCH_12, 3000, 6)).is_equal(-1)


# AC-4: Kai-Kreuzprüfung kai_preis · (kais_max − kleinster start_kais) <= 10^13.
func test_kai_kreuzpruefung() -> void:
	_angenommen({&"kai_preis": ZEHN_HOCH_12, &"kais_max": 11})
	_abgelehnt({&"kai_preis": ZEHN_HOCH_12, &"kais_max": 12}, &"kreuz.kai_preis")


func test_kai_kreuzpruefung_nimmt_den_kleinsten_start_kais() -> void:
	# Mit kleinstem start_kais 2 ist kais_max 12 noch gültig (10 · 10^12).
	_angenommen({&"kai_preis": ZEHN_HOCH_12, &"kais_max": 12}, [2, 3, 4])


# AC-4: start_kais an Hafen 3 <= kais_max.
func test_start_kais_darf_kais_max_nicht_uebersteigen() -> void:
	_angenommen({&"kais_max": 4, &"startladung_teu": 0}, [1, 1, 4, 1])
	_abgelehnt({&"kais_max": 4, &"startladung_teu": 0}, &"kreuz.start_kais", [1, 1, 5, 1])
	_abgelehnt({&"kais_max": 3}, &"kreuz.start_kais", [1, 1, 4, 1])


func test_kais_max_grenzen() -> void:
	_angenommen({&"kais_max": 2})
	_angenommen({&"kais_max": 16, &"kai_preis": 1000000})
	_abgelehnt({&"kais_max": 1}, &"kais_max")
	_abgelehnt({&"kais_max": 17}, &"kais_max")


func test_ac4_startladung_teu_von_0_bis_kapazitaet() -> void:
	_angenommen({&"startladung_teu": 0})
	_angenommen({&"startladung_teu": 120})
	_abgelehnt({&"startladung_teu": -1}, &"startladung_teu")
	_abgelehnt({&"startladung_teu": 121}, &"startladung_teu")


func test_start_takt_stufe_ist_gueltiger_index() -> void:
	_angenommen({&"start_takt_stufe": 0})
	_angenommen({&"start_takt_stufe": 3})
	_abgelehnt({&"start_takt_stufe": -1}, &"start_takt_stufe")
	_abgelehnt({&"start_takt_stufe": 4}, &"start_takt_stufe")


func test_stil_min_linien_bis_linien_max() -> void:
	_angenommen({&"stil_min_linien": 1})
	_angenommen({&"stil_min_linien": 12})
	_abgelehnt({&"stil_min_linien": 0}, &"stil_min_linien")
	_abgelehnt({&"stil_min_linien": 13}, &"stil_min_linien")


func test_stil_min_haefen_grenzen() -> void:
	_angenommen({&"stil_min_haefen": 2})
	_angenommen({&"stil_min_haefen": 12})
	_abgelehnt({&"stil_min_haefen": 1}, &"stil_min_haefen")
	_abgelehnt({&"stil_min_haefen": 13}, &"stil_min_haefen")


func test_schwellenpaar() -> void:
	_angenommen({&"stil_direkt_max_pm": 400, &"stil_hub_min_pm": 650})
	_angenommen({&"stil_direkt_max_pm": 0, &"stil_hub_min_pm": 1000})
	_angenommen({&"stil_direkt_max_pm": 649, &"stil_hub_min_pm": 650})
	_abgelehnt({&"stil_direkt_max_pm": 650, &"stil_hub_min_pm": 650}, &"stil_hub_min_pm")
	_abgelehnt({&"stil_direkt_max_pm": 651, &"stil_hub_min_pm": 650}, &"stil_hub_min_pm")
	_abgelehnt({&"stil_direkt_max_pm": -1, &"stil_hub_min_pm": 650}, &"stil_direkt_max_pm")
	_abgelehnt({&"stil_direkt_max_pm": 400, &"stil_hub_min_pm": 1001}, &"stil_hub_min_pm")


# Abschnitt als Text lesen (ADR-0004 Abschnitt 2).
func test_aus_abschnitt_liest_texte() -> void:
	var p: InvestitionenRegeldaten.Pruefung = InvestitionenRegeldaten.aus_abschnitt(_abschnitt({}), 6, [1, 1], 4, 12, 120)
	assert_array(p.fehler).is_empty()
	assert_int(p.regeldaten.region_basis()).is_equal(6000000)


func test_aus_abschnitt_meldet_fehlenden_und_nicht_ganzzahligen_wert() -> void:
	var a: Dictionary = _abschnitt({})
	a.erase("kai_preis")
	a["linie_preis"] = "2.5"
	var p: InvestitionenRegeldaten.Pruefung = InvestitionenRegeldaten.aus_abschnitt(a, 6, [1, 1], 4, 12, 120)
	assert_array(p.fehler).is_equal([&"linie_preis", &"kai_preis"])
	assert_object(p.regeldaten).is_null()
	a["linie_preis"] = 2000000
	assert_array(InvestitionenRegeldaten.aus_abschnitt(a, 6, [1, 1], 4, 12, 120).fehler).contains([&"linie_preis"])
