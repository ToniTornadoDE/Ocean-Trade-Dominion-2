## Ladepfad der Regeldaten von Investitionen und Netzstile (Story investitionen/002, GDD AC-3, AC-4, AC-35, ADR-0004
## Abschnitt 2 und 5). Der Lader liest den Abschnitt `investitionen` nach `liniennetz` und reicht Regionenzahl, `start_kais`
## je Hafen, Zahl der Taktstufen und `linien_max` hinein. Die Fixture `regeldaten_in0.json` trägt die Startwerte `IN0`
## (Welt des MVP mit 6 Regionen und 12 Häfen); Tests ändern sie im Speicher und rechnen den Abdruck des Abschnitts neu.
extends GdUnitTestSuite

const IN0_PFAD: String = "res://tests/fixtures/investitionen-und-netzstile/regeldaten_in0.json"
const BESTAND_PFAD: String = "res://assets/data/regeldaten/regeldaten.json"
const ABSCHNITT: String = "investitionen"


func _buendel(pfad: String = IN0_PFAD) -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string(pfad)) as Dictionary


# Rechnet die Abdrücke der Abschnitte `investitionen` und `welt` neu und lädt.
func _laden(b: Dictionary) -> LadeBefund:
	for name: String in [ABSCHNITT, "welt"]:
		var a: Dictionary = b[name] as Dictionary
		a.erase("abdruck")
		a["abdruck"] = Abdruck.rechnen(a)
	return RegeldatenLader.new().laden(JSON.stringify(b), "", "", "")


func _mit(aenderung: Dictionary) -> LadeBefund:
	var b: Dictionary = _buendel()
	for name: String in aenderung:
		(b[ABSCHNITT] as Dictionary)[name] = str(aenderung[name])
	return _laden(b)


func _angenommen(aenderung: Dictionary) -> void:
	var befund: LadeBefund = _mit(aenderung)
	assert_object(befund.verstoss_a).is_null()
	assert_bool(befund.ist_gueltig()).is_true()
	assert_object(befund.investitionen_regeldaten).is_not_null()


func _abgelehnt(aenderung: Dictionary, feld: String) -> void:
	var befund: LadeBefund = _mit(aenderung)
	assert_object(befund.verstoss_a).is_not_null()
	assert_int(befund.verstoss_a.stufe).is_equal(2)
	assert_str(String(befund.verstoss_a.abschnitt)).is_equal(ABSCHNITT)
	assert_str(String(befund.verstoss_a.feld)).is_equal(feld)
	assert_object(befund.regeln).is_null()
	assert_object(befund.investitionen_regeldaten).is_null()


func test_in0_laedt_und_liefert_das_typisierte_objekt() -> void:
	var befund: LadeBefund = _laden(_buendel())
	assert_object(befund.verstoss_a).is_null()
	var r: InvestitionenRegeldaten = befund.investitionen_regeldaten
	assert_object(r).is_not_null()
	assert_int(r.kais_max()).is_equal(4)
	assert_int(r.region_basis()).is_equal(6000000)


func test_bundel_ohne_abschnitt_laedt_ohne_objekt() -> void:
	var b: Dictionary = _buendel()
	b.erase(ABSCHNITT)
	var befund: LadeBefund = _laden_ohne_abschnitt(b)
	assert_object(befund.verstoss_a).is_null()
	assert_object(befund.investitionen_regeldaten).is_null()


func _laden_ohne_abschnitt(b: Dictionary) -> LadeBefund:
	var a: Dictionary = b["welt"] as Dictionary
	a.erase("abdruck")
	a["abdruck"] = Abdruck.rechnen(a)
	return RegeldatenLader.new().laden(JSON.stringify(b), "", "", "")


# AC-3: 6 Regionen, Faktor 3000, region_preis(5) = 81 · basis.
func test_ac3_region_basis_an_der_grenze_von_10_hoch_13() -> void:
	_angenommen({"region_basis": 123456790123, "region_faktor_pm": 3000})
	_abgelehnt({"region_basis": 123456790124, "region_faktor_pm": 3000}, "kreuz.region_preis")


# AC-3, Regel 13: Die Ablehnung betrifft nur die neuen Daten; die alten Regeldaten bleiben gültig.
func test_ac3_ablehnung_laesst_die_alten_regeldaten_unberuehrt() -> void:
	var alt: LadeBefund = _laden(_buendel())
	var neu: LadeBefund = _mit({"region_basis": 123456790124, "region_faktor_pm": 3000})
	assert_bool(neu.ist_gueltig()).is_false()
	assert_bool(alt.ist_gueltig()).is_true()
	assert_int(alt.investitionen_regeldaten.region_basis()).is_equal(6000000)


# AC-4: je Wert angenommen und abgelehnt über den Ladepfad.
func test_ac4_preise() -> void:
	_angenommen({"linie_preis": 1})
	_angenommen({"linie_preis": 1000000000000})
	_abgelehnt({"linie_preis": 0}, "linie_preis")
	_abgelehnt({"linie_preis": 1000000000001}, "linie_preis")
	_angenommen({"kai_preis": 1000000000000})
	_abgelehnt({"kai_preis": 1000000000001}, "kai_preis")
	_abgelehnt({"kai_preis": 0}, "kai_preis")


func test_ac4_region_werte_und_rundungspruefung() -> void:
	_angenommen({"region_basis": 1, "region_faktor_pm": 1500})
	_angenommen({"region_basis": 1000000000000, "region_faktor_pm": 1001})
	_abgelehnt({"region_basis": 0}, "region_basis")
	_abgelehnt({"region_basis": 1000000000001, "region_faktor_pm": 1001}, "region_basis")
	_angenommen({"region_faktor_pm": 1001})
	_abgelehnt({"region_faktor_pm": 1000}, "region_faktor_pm")
	_abgelehnt({"region_faktor_pm": 3001}, "region_faktor_pm")
	_angenommen({"region_basis": 500, "region_faktor_pm": 1001})
	_abgelehnt({"region_basis": 1, "region_faktor_pm": 1499}, "kreuz.region_rundung")
	_abgelehnt({"region_basis": 499, "region_faktor_pm": 1001}, "kreuz.region_rundung")


func test_ac4_kai_kreuzpruefung_und_kais_max() -> void:
	_angenommen({"kai_preis": 1000000000000, "kais_max": 11})
	_abgelehnt({"kai_preis": 1000000000000, "kais_max": 12}, "kreuz.kai_preis")
	_angenommen({"kais_max": 2})
	_angenommen({"kais_max": 16, "kai_preis": 1000000})
	_abgelehnt({"kais_max": 1}, "kais_max")
	_abgelehnt({"kais_max": 17}, "kais_max")
	_angenommen({"startladung_teu": 0})
	_angenommen({"startladung_teu": 120})
	_abgelehnt({"startladung_teu": -1}, "startladung_teu")
	_abgelehnt({"startladung_teu": 121}, "startladung_teu")


# AC-4: start_kais an Hafen 3 aus den Weltdaten (Schema: 1 bis 4).
func test_ac4_start_kais_an_hafen_3_gegen_kais_max() -> void:
	var b: Dictionary = _buendel()
	_welt_start_kais(b, "3", "4")
	var befund: LadeBefund = _laden(b)
	assert_object(befund.verstoss_a).is_null()
	b = _buendel()
	_welt_start_kais(b, "3", "4")
	(b[ABSCHNITT] as Dictionary)["kais_max"] = "3"
	befund = _laden(b)
	assert_object(befund.verstoss_a).is_not_null()
	assert_str(String(befund.verstoss_a.abschnitt)).is_equal(ABSCHNITT)
	assert_str(String(befund.verstoss_a.feld)).is_equal("kreuz.start_kais")


# AC-4: start_kais 5 ist schon im Schema der Weltdaten (Maximum 4) unzulässig; der Lader lehnt vor Investitionen ab.
func test_ac4_start_kais_5_lehnt_schon_die_welt_ab() -> void:
	var b: Dictionary = _buendel()
	_welt_start_kais(b, "3", "5")
	var befund: LadeBefund = _laden(b)
	assert_object(befund.verstoss_a).is_not_null()
	assert_str(String(befund.verstoss_a.abschnitt)).is_equal("welt")


func _welt_start_kais(b: Dictionary, hafen: String, wert: String) -> void:
	for h: Variant in (b["welt"] as Dictionary)["haefen"] as Array:
		if (h as Dictionary)["id"] == hafen:
			(h as Dictionary)["start_kais"] = wert


func test_ac4_stilwerte_und_schwellenpaar() -> void:
	_angenommen({"start_takt_stufe": 3})
	_abgelehnt({"start_takt_stufe": 4}, "start_takt_stufe")
	_abgelehnt({"start_takt_stufe": -1}, "start_takt_stufe")
	_angenommen({"stil_min_linien": 12})
	_abgelehnt({"stil_min_linien": 13}, "stil_min_linien")
	_abgelehnt({"stil_min_linien": 0}, "stil_min_linien")
	_angenommen({"stil_min_haefen": 12})
	_abgelehnt({"stil_min_haefen": 13}, "stil_min_haefen")
	_abgelehnt({"stil_min_haefen": 1}, "stil_min_haefen")
	_angenommen({"stil_direkt_max_pm": 649, "stil_hub_min_pm": 650})
	_angenommen({"stil_direkt_max_pm": 0, "stil_hub_min_pm": 1000})
	_abgelehnt({"stil_direkt_max_pm": 650, "stil_hub_min_pm": 650}, "stil_hub_min_pm")
	_abgelehnt({"stil_direkt_max_pm": -1, "stil_hub_min_pm": 650}, "stil_direkt_max_pm")
	_abgelehnt({"stil_direkt_max_pm": 400, "stil_hub_min_pm": 1001}, "stil_hub_min_pm")


func test_ac4_fehlender_und_nicht_ganzzahliger_wert() -> void:
	var b: Dictionary = _buendel()
	(b[ABSCHNITT] as Dictionary).erase("kai_preis")
	var befund: LadeBefund = _laden(b)
	assert_str(String(befund.verstoss_a.feld)).is_equal("kai_preis")
	assert_str(String(befund.verstoss_a.art)).is_equal("feld_fehlt")
	b = _buendel()
	(b[ABSCHNITT] as Dictionary)["linie_preis"] = "2.5"
	befund = _laden(b)
	assert_str(String(befund.verstoss_a.feld)).is_equal("linie_preis")
	assert_str(String(befund.verstoss_a.art)).is_equal("nicht_ganzzahlig")


func test_abschnitt_ohne_liniennetz_ist_verstoss() -> void:
	var b: Dictionary = _buendel()
	b.erase("liniennetz")
	var befund: LadeBefund = _laden(b)
	assert_object(befund.verstoss_a).is_not_null()
	assert_str(String(befund.verstoss_a.abschnitt)).is_equal(ABSCHNITT)
	assert_str(String(befund.verstoss_a.art)).is_equal("feld_fehlt")
	assert_str(String(befund.verstoss_a.feld)).is_equal("liniennetz")


# AC-35: die ausgelieferten Regeldaten.
func test_ac35_ausgelieferte_regeldaten_entsprechen_den_startwerten() -> void:
	var b: Dictionary = _buendel(BESTAND_PFAD)
	var befund: LadeBefund = RegeldatenLader.new().laden(JSON.stringify(b), "", "", "")
	assert_object(befund.verstoss_a).is_null()
	var r: InvestitionenRegeldaten = befund.investitionen_regeldaten
	assert_object(r).is_not_null()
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
	# Kreuzprüfungen mit den Startwerten.
	assert_int(InvestitionenRegeldaten.region_preis_pruefwert(r.region_basis(), r.region_faktor_pm(), 6)).is_equal(62985600)
	assert_int(r.region_basis() * (r.region_faktor_pm() - 1000)).is_greater_equal(500)
	assert_int(r.kai_preis() * (r.kais_max() - 1)).is_less_equal(10000000000000)
	var welt: WeltLeser = befund.regeln.welt
	assert_int(welt.feld(WeltLeser.ART_KLASSE, 1, &"kaufpreis")).is_equal(7200000)
	assert_int(welt.feld(WeltLeser.ART_KLASSE, 2, &"kaufpreis")).is_equal(24000000)


# Ladepfad-Regel: Die Fixture IN0 trägt dieselben Werte wie der Bestand, nur ohne Startladung (GDD, Testvoraussetzungen).
func test_fixture_in0_gleicht_dem_bestand_im_abschnitt() -> void:
	var fixture: Dictionary = _buendel()[ABSCHNITT] as Dictionary
	var bestand: Dictionary = _buendel(BESTAND_PFAD)[ABSCHNITT] as Dictionary
	assert_str(fixture["startladung_teu"] as String).is_equal("0")
	assert_str(bestand["startladung_teu"] as String).is_equal("120")
	for abschnitt: Dictionary in [fixture, bestand]:
		abschnitt.erase("startladung_teu")
		abschnitt.erase("abdruck")
	assert_dict(fixture).is_equal(bestand)


# Host-Aufbau: Investitionen erhält die Regeldaten, Engpass `kais_max` aus dem Abschnitt.
func test_host_systeme_reichen_regeldaten_und_kais_max_weiter() -> void:
	var b: Dictionary = _buendel()
	(b[ABSCHNITT] as Dictionary)["kais_max"] = "6"
	var befund: LadeBefund = _laden(b)
	var systeme: Array[Fachsystem] = HostSysteme.bauen(befund, KernEinstellungen.new())
	var inv: Investitionen = null
	for s: Fachsystem in systeme:
		if s is Investitionen:
			inv = s as Investitionen
	assert_object(inv).is_not_null()
	assert_int(inv.regeldaten().kais_max()).is_equal(6)
	assert_int(inv.kopieren().regeldaten().kais_max()).is_equal(6)


# `kais_max` aus den Regeldaten wirkt im Engpass: Zahl 6 ist mit kais_max 6 kein `kais_ungueltig`, mit der Vorbelegung 4 schon.
func test_kais_max_wirkt_im_engpass() -> void:
	var b: Dictionary = _buendel()
	(b[ABSCHNITT] as Dictionary)["kais_max"] = "6"
	var mit: Engpass = _engpass(_laden(b))
	assert_str(String(mit.api().kais_setzen_pruefen(1, 1, 6).grund)).is_not_equal("kais_ungueltig")
	assert_str(String(mit.api().kais_setzen_pruefen(1, 1, 7).grund)).is_equal("kais_ungueltig")
	var ohne: Engpass = _engpass(_laden(_buendel()))
	assert_str(String(ohne.api().kais_setzen_pruefen(1, 1, 5).grund)).is_equal("kais_ungueltig")


func _engpass(befund: LadeBefund) -> Engpass:
	for s: Fachsystem in HostSysteme.bauen(befund, KernEinstellungen.new()):
		if s is Engpass:
			return s as Engpass
	return null
