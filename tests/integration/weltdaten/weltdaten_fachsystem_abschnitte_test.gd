## Ladepfad der Regeldaten-Abschnitte von Schiffe, Engpass, Fracht, Liniennetz und Wirtschaft
## (Weltdaten Story 030, ADR-0004 Abschnitt 1, 2 und 5). Prüft die echten Daten und je Abschnitt einen
## Wert außerhalb seines Bereichs sowie die Kreuzprüfungen.
extends GdUnitTestSuite

const PFAD: String = "res://assets/data/regeldaten/regeldaten.json"
const ABSCHNITTE: Array[String] = ["schiffe", "engpass", "fracht", "liniennetz", "wirtschaft"]


func _buendel() -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string(PFAD)) as Dictionary


# Lädt das Bündel; der Abdruck des geänderten Abschnitts wird neu gerechnet, damit Stufe 1 besteht.
func _laden(b: Dictionary, geaendert: String = "") -> LadeBefund:
	if geaendert != "":
		var a: Dictionary = b[geaendert] as Dictionary
		a.erase("abdruck")
		a["abdruck"] = Abdruck.rechnen(a)
	return RegeldatenLader.new().laden(JSON.stringify(b), "", "", "")


func _pruefe_verstoss(befund: LadeBefund, abschnitt: String, wert: String) -> void:
	assert_object(befund.verstoss_a).is_not_null()
	assert_int(befund.verstoss_a.stufe).is_equal(2)
	assert_str(String(befund.verstoss_a.abschnitt)).is_equal(abschnitt)
	assert_str(String(befund.verstoss_a.feld)).is_equal(wert)
	assert_object(befund.regeln).is_null()


# AC-1, AC-2: echte Daten tragen alle fünf Abschnitte mit Abdruck und laden ohne Verstoß.
func test_echte_daten_liefern_fuenf_objekte() -> void:
	var b: Dictionary = _buendel()
	for name: String in ABSCHNITTE:
		assert_bool(b.get(name) is Dictionary).is_true()
		assert_str(str((b[name] as Dictionary).get("abdruck", ""))).has_length(64)
	var befund: LadeBefund = _laden(b)
	assert_object(befund.verstoss_a).is_null()
	assert_bool(befund.ist_gueltig()).is_true()
	assert_object(befund.schiffe_regeldaten).is_not_null()
	assert_object(befund.engpass_regeldaten).is_not_null()
	assert_object(befund.fracht_regeln).is_not_null()
	assert_object(befund.liniennetz_regeldaten).is_not_null()
	assert_object(befund.wirtschaft_regeldaten).is_not_null()


# AC-1: Startwerte aus den GDDs.
func test_startwerte_stimmen_mit_den_gdds() -> void:
	var befund: LadeBefund = _laden(_buendel())
	assert_int(befund.schiffe_regeldaten.grund_s).is_equal(1200)
	assert_int(befund.engpass_regeldaten.umstieg_grenze_teu).is_equal(600)
	assert_int(befund.fracht_regeln.wert(&"deckel_teu")).is_equal(600)
	assert_int(befund.fracht_regeln.haefen().size()).is_equal(12)
	assert_int(befund.liniennetz_regeldaten.linien_max()).is_equal(12)
	assert_int(befund.wirtschaft_regeldaten.startkapital).is_equal(10_000_000)


# AC-3: je Abschnitt ein Wert außerhalb seines Bereichs.
func test_schiffe_wert_ausserhalb_ist_verstoss_klasse_a() -> void:
	var b: Dictionary = _buendel()
	(b["schiffe"] as Dictionary)["grund_s"] = "599"
	_pruefe_verstoss(_laden(b, "schiffe"), "schiffe", "grund_s")


func test_engpass_wert_ausserhalb_ist_verstoss_klasse_a() -> void:
	var b: Dictionary = _buendel()
	(b["engpass"] as Dictionary)["kurz_teu"] = "301"
	_pruefe_verstoss(_laden(b, "engpass"), "engpass", "kurz_teu")


func test_fracht_wert_ausserhalb_ist_verstoss_klasse_a() -> void:
	var b: Dictionary = _buendel()
	(b["fracht"] as Dictionary)["deckel_teu"] = "119"
	_pruefe_verstoss(_laden(b, "fracht"), "fracht", "deckel_teu")


func test_liniennetz_wert_ausserhalb_ist_verstoss_klasse_a() -> void:
	var b: Dictionary = _buendel()
	(b["liniennetz"] as Dictionary)["linien_max"] = "21"
	_pruefe_verstoss(_laden(b, "liniennetz"), "liniennetz", "linien_max")


func test_wirtschaft_wert_ausserhalb_ist_verstoss_klasse_a() -> void:
	var b: Dictionary = _buendel()
	(b["wirtschaft"] as Dictionary)["rahmen_pm"] = "801"
	_pruefe_verstoss(_laden(b, "wirtschaft"), "wirtschaft", "rahmen_pm")


func test_nicht_ganzzahliger_wert_ist_verstoss_mit_art() -> void:
	var b: Dictionary = _buendel()
	(b["schiffe"] as Dictionary)["je_teu_s"] = "6.5"
	var befund: LadeBefund = _laden(b, "schiffe")
	_pruefe_verstoss(befund, "schiffe", "je_teu_s")
	assert_str(String(befund.verstoss_a.art)).is_equal("nicht_ganzzahlig")


# AC-4: Kreuzprüfungen.
func test_umstieg_grenze_unter_doppelter_kapazitaet_ist_verstoss() -> void:
	var b: Dictionary = _buendel()
	(b["engpass"] as Dictionary)["umstieg_grenze_teu"] = "599"
	_pruefe_verstoss(_laden(b, "engpass"), "engpass", "umstieg_grenze_teu")
	(b["engpass"] as Dictionary)["umstieg_grenze_teu"] = "600"
	assert_object(_laden(b, "engpass").verstoss_a).is_null()


func test_fracht_startwert_ohne_hafen_der_welt_ist_verstoss() -> void:
	var b: Dictionary = _buendel()
	var start: Dictionary = (b["fracht"] as Dictionary)["startwerte"] as Dictionary
	start["13"] = (start["12"] as Dictionary).duplicate()
	_pruefe_verstoss(_laden(b, "fracht"), "fracht", "startwerte.13")


# Reihenfolge: ein Fehler in Schiffe wird vor einem Fehler in Wirtschaft gemeldet.
func test_erster_fehler_folgt_der_festen_reihenfolge() -> void:
	var b: Dictionary = _buendel()
	(b["wirtschaft"] as Dictionary)["rahmen_pm"] = "801"
	(b["schiffe"] as Dictionary)["grund_s"] = "599"
	(b["schiffe"] as Dictionary).erase("abdruck")
	(b["schiffe"] as Dictionary)["abdruck"] = Abdruck.rechnen(b["schiffe"] as Dictionary)
	_pruefe_verstoss(_laden(b, "wirtschaft"), "schiffe", "grund_s")


# Abschnitt `kern` (GDD simulationskern, Tuning Knobs): `ereignisse_je_sekunde_max`, Klasse A.
func test_kern_echte_daten_tragen_ereignisse_je_sekunde_max() -> void:
	assert_int(_laden(_buendel()).regeln.ereignisse_je_sekunde_max()).is_equal(7000)


func test_kern_wert_ausserhalb_ist_verstoss_klasse_a() -> void:
	for wert: String in ["0", "-1", "68401"]:
		var b: Dictionary = _buendel()
		(b["kern"] as Dictionary)["ereignisse_je_sekunde_max"] = wert
		var befund: LadeBefund = _laden(b, "kern")
		_pruefe_verstoss(befund, "kern", "ereignisse_je_sekunde_max")
		assert_str(String(befund.verstoss_a.art)).is_equal("bereich")


func test_kern_grenzen_sind_gueltig() -> void:
	for wert: String in ["1", "68400"]:
		var b: Dictionary = _buendel()
		(b["kern"] as Dictionary)["ereignisse_je_sekunde_max"] = wert
		assert_int(_laden(b, "kern").regeln.ereignisse_je_sekunde_max()).is_equal(wert.to_int())


func test_kern_wert_fehlt_oder_ist_keine_ganzzahl() -> void:
	var ohne: Dictionary = _buendel()
	(ohne["kern"] as Dictionary).erase("ereignisse_je_sekunde_max")
	(ohne["kern"] as Dictionary)["anderer_wert"] = "1"
	var befund: LadeBefund = _laden(ohne, "kern")
	_pruefe_verstoss(befund, "kern", "ereignisse_je_sekunde_max")
	assert_str(String(befund.verstoss_a.art)).is_equal("feld_fehlt")
	var krumm: Dictionary = _buendel()
	(krumm["kern"] as Dictionary)["ereignisse_je_sekunde_max"] = "7000.5"
	befund = _laden(krumm, "kern")
	_pruefe_verstoss(befund, "kern", "ereignisse_je_sekunde_max")
	assert_str(String(befund.verstoss_a.art)).is_equal("nicht_ganzzahlig")
