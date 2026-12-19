## Prüft den echten Bestand: Der Abschnitt `ereignisse` der ausgelieferten Regeldaten lädt ohne Verstoß
## und ohne Warnung (Ereignisse Story 001, Übertrag S15-11; GDD AC-22 bis AC-24, ADR-0004 Abschnitt 1).
## Der Test liest `res://assets/data/regeldaten/regeldaten.json` und pinnt nur Eigenschaften, die das GDD
## verlangt (Prüfungen 1 bis 7), keine Balancewerte.
extends GdUnitTestSuite

const REGELDATEN_PFAD: String = "res://assets/data/regeldaten/regeldaten.json"
## Anzahl der Häfen im MVP (GDD „Inhalt des MVP“).
const HAFEN_ZAHL: int = 12
## Mindestens ein Anlass je Richtung, sonst kennt Prüfung 7 keinen Normalfall.
const SCHLUESSEL_REIHE: Array[String] = ["ernte", "hafenmesse", "hafenstreik", "handelsabkommen", "sturmsaison", "zollstreit"]


func _roh() -> String:
	return FileAccess.get_file_as_string(REGELDATEN_PFAD)


# Die Ereignis-Regeln laden aus dem echten Bündel: gültig, kein Verstoß, kein Protokolleintrag (keine Warnung).
func test_echte_regeldaten_laden_die_ereignis_regeln_ohne_verstoss_und_warnung() -> void:
	var befund: LadeBefund = RegeldatenLader.new().laden(_roh(), "", "", "")
	assert_bool(befund.ist_gueltig()).is_true()
	assert_object(befund.verstoss_a).is_null()
	assert_array(befund.protokoll).is_empty()
	assert_object(befund.ereignis_regeln).is_not_null()


# Sollwert aus den echten Vorgaben (Prognose Story 002), nicht aus der Konstante.
func _horizont_s() -> int:
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/data/stellschrauben/vorgaben.json")) as Dictionary
	return (d["horizont_s"] as String).to_int()


# Der Abschnitt ist vollständig und in Schlüsselreihenfolge gehalten (Grundlage für `kum`).
func test_echte_anlassliste_ist_vollstaendig_und_geordnet() -> void:
	var regeln: EreignisRegeln = RegeldatenLader.new().laden(_roh(), "", "", "").ereignis_regeln
	assert_int(regeln.anlass_zahl()).is_equal(SCHLUESSEL_REIHE.size())
	for i: int in SCHLUESSEL_REIHE.size():
		assert_str(str(regeln.anlass(i)[&"schluessel"])).is_equal(SCHLUESSEL_REIHE[i])
	assert_int(regeln.gewicht_summe()).is_greater(0)
	assert_int(regeln.vorlauf_s).is_greater(_horizont_s())


# Prüfungen 1 bis 7 direkt gegen den echten Abschnitt: kein Verstoß und keine Warnung.
func test_echter_abschnitt_besteht_pruefungen_1_bis_7_ohne_warnung() -> void:
	var buendel: Dictionary = JSON.parse_string(_roh()) as Dictionary
	var abschnitt: Dictionary = buendel[String(EreignisRegelnPruefung.ABSCHNITT)] as Dictionary
	var warnungen: Array[Verstoss] = []
	var v: Verstoss = EreignisRegelnPruefung.pruefen(abschnitt, _horizont_s(), HAFEN_ZAHL, warnungen)
	assert_object(v).is_null()
	assert_array(warnungen).is_empty()
