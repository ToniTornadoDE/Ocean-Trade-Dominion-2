## Prüft den echten MVP-Datenbestand (Weltdaten Story 026, GDD AC-28, ADR-0004 Abschnitt 1 und 7).
## Liest die realen Dateien unter `res://assets/data/regeldaten/` und `res://assets/data/darstellung/`
## über `FileAccess`; der Lader bekommt weiter Text. Quelldaten aus weltdaten/027; die Karte ist am 2026-12-14
## vom Nutzer freigegeben. Der Test pinnt Kennungen, Zählungen und das Distanzband des GDD „Inhalt des MVP“.
extends GdUnitTestSuite

const ORDNER: String = "res://assets/data/regeldaten"
const QUELLE: String = "res://assets/data/regeldaten/quelle"
const DARSTELLUNG: String = "res://assets/data/darstellung/weltkarte.json"
## Küstenlinien im Export (Nachtrag 2026-12-22 zu ADR-0004 Abschnitt 1).
const KUESTEN: String = "res://assets/data/darstellung/kuesten.json"
## Kennungen aus GDD „Inhalt des MVP“.
const REGIONEN: Array[int] = [1, 2, 3, 4, 5, 6]
const HAEFEN: Array[int] = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12]
const KLASSEN: Array[int] = [1, 2]
## Kürzeste Distanz im MVP (GDD Wertebereiche).
const DISTANZ_KUERZESTE: int = 65
## Längste Distanz im MVP (GDD Wertebereiche, Band 65 bis 855 sm, Karte vom Nutzer freigegeben 2026-12-14).
const DISTANZ_LAENGSTE: int = 855
## Version der Regeldaten nach investitionen/018 (`startladung_teu`).
const REGELDATEN_VERSION: String = "15"
## Wertebereich einer Distanz in sm (GDD Tuning Knobs); `WerkzeugLauf.DISTANZ_MAX` ist derselbe Wert.
const DISTANZ_GRENZE_MAX: int = 1000


func _lesen(pfad: String) -> String:
	return FileAccess.get_file_as_string(pfad)


func _befund() -> LadeBefund:
	return RegeldatenLader.new().laden(_lesen(ORDNER.path_join("regeldaten.json")), "", "", "")


func _ids(werte: PackedInt64Array) -> Array[int]:
	var aus: Array[int] = []
	for w: int in werte:
		aus.append(w)
	aus.sort()
	return aus


# AC 1: die reale Datei besteht die Ladeprüfung.
func test_reale_regeldaten_bestehen_die_ladepruefung() -> void:
	var befund: LadeBefund = _befund()
	assert_bool(befund.ist_gueltig()).is_true()
	assert_object(befund.verstoss_a).is_null()


# AC 1: 6 Regionen, 12 Häfen, 66 Distanzen, 2 Klassen mit den Kennungen des GDD.
func test_zaehlung_und_kennungen_entsprechen_dem_gdd() -> void:
	var welt: WeltLeser = _befund().regeln.welt
	assert_array(_ids(welt.regionen())).is_equal(REGIONEN)
	assert_array(_ids(welt.haefen())).is_equal(HAEFEN)
	assert_array(_ids(welt.klassen())).is_equal(KLASSEN)
	assert_int(welt.distanz_paare().size()).is_equal(66)


# AC 1: Hafen-Region-Zuordnung wie im GDD (je zwei Häfen je Region).
func test_haefen_liegen_in_den_gdd_regionen() -> void:
	var welt: WeltLeser = _befund().regeln.welt
	for hafen: int in HAEFEN:
		assert_int(welt.feld(WeltLeser.ART_HAFEN, hafen, &"region_id")).is_equal((hafen + 1) / 2)


# AC 2: das Band der Distanzen: kürzeste 65, längste 855 sm (GDD Wertebereiche, Freigabe 2026-12-14),
# alle im Wertebereich 30 bis 1000.
func test_distanzen_liegen_im_gdd_band_65_bis_855() -> void:
	var welt: WeltLeser = _befund().regeln.welt
	var kleinste: int = DISTANZ_GRENZE_MAX
	var groesste: int = 0
	for paar: Vector2i in welt.distanz_paare():
		var d: int = welt.distanz(paar.x, paar.y)
		kleinste = mini(kleinste, d)
		groesste = maxi(groesste, d)
	assert_int(kleinste).is_equal(DISTANZ_KUERZESTE)
	assert_int(groesste).is_equal(DISTANZ_LAENGSTE)
	assert_int(groesste).is_less_equal(DISTANZ_GRENZE_MAX)


# Die Regeldaten haben Version 8 und behalten den Abschnitt `ereignisse` mit `ereignisarten`.
func test_regeldaten_version_6_behaelt_abschnitt_ereignisse() -> void:
	var regel: Dictionary = JSON.parse_string(_lesen(ORDNER.path_join("regeldaten.json"))) as Dictionary
	assert_str(str(regel["regeldaten_version"])).is_equal(REGELDATEN_VERSION)
	var ereignisse: Dictionary = regel["ereignisse"] as Dictionary
	assert_int((ereignisse["ereignisarten"] as Array).size()).is_greater(0)


# AC 3: kennungen.json enthält alle 6 + 12 + 2 Kennungen, alle aktiv.
func test_kennungen_json_enthaelt_alle_kennungen() -> void:
	var daten: Variant = JSON.parse_string(_lesen(ORDNER.path_join("kennungen.json")))
	assert_bool(daten is Dictionary).is_true()
	var k: Dictionary = (daten as Dictionary)["kennungen"] as Dictionary
	var erwartet: Dictionary = {"region": REGIONEN, "hafen": HAEFEN, "klasse": KLASSEN}
	for art: String in erwartet.keys():
		var eintraege: Dictionary = k[art] as Dictionary
		var ids: Array = erwartet[art] as Array
		assert_int(eintraege.size()).is_equal(ids.size())
		for id: int in ids:
			assert_str(str(eintraege.get(str(id), ""))).is_equal("aktiv")


# Der Abdruck in regeldaten.json steht in abdruecke.json: ein Eintrag je Version (1: nur welt; 2 bis 5: mit
# Abschnitt ereignisse, ereignisse/001; 6: mit den fünf Fachsystem-Abschnitten, weltdaten/030; 7: mit `identitaet`, identitaet/001), der letzte gehört zur Version der Regeldaten.
func test_abdruck_und_version_sind_in_abdruecke_json_eingetragen() -> void:
	var regel: Dictionary = JSON.parse_string(_lesen(ORDNER.path_join("regeldaten.json"))) as Dictionary
	var ab: Dictionary = JSON.parse_string(_lesen(ORDNER.path_join("abdruecke.json"))) as Dictionary
	var versionen: Array = ab["versionen"] as Array
	assert_int(versionen.size()).is_equal(15)
	var eintrag: Dictionary = versionen[versionen.size() - 1] as Dictionary
	assert_str(str(eintrag["regeldaten_version"])).is_equal(str(regel["regeldaten_version"]))
	assert_str(str((eintrag["abdruecke"] as Dictionary)["welt"])) \
		.is_equal(str((regel["welt"] as Dictionary)["abdruck"]))


# AC 2 und Handschrift-Wächter: das Werkzeug baut die echten Quellen ohne Abbruch, nennt 660 Dreiecke,
# und der Bestand ist genau seine Ausgabe (ein Lauf, er dauert etwa 25 s).
func test_bestand_ist_die_ausgabe_des_werkzeugs() -> void:
	var texte: Dictionary = {}
	for name: String in [WerkzeugLauf.DATEI_QUELLE, WerkzeugLauf.DATEI_KARTE, WerkzeugLauf.DATEI_KUESTEN]:
		texte[name] = _lesen(QUELLE.path_join(name))
	var k: WerkzeugKonstanten = WerkzeugKonstanten.laden(WerkzeugKonstanten.PFAD)
	var erg: WerkzeugLauf.LaufErgebnis = WerkzeugLauf.bauen(texte, k,
		_lesen(ORDNER.path_join(WerkzeugLauf.DATEI_ABDRUECKE)),
		_lesen(ORDNER.path_join(WerkzeugLauf.DATEI_KENNUNGEN)))
	assert_array(erg.verstoesse).is_empty()
	assert_int(erg.dreiecke_geprueft).is_equal(660)
	assert_int(erg.exit_code()).is_equal(0)
	for name: String in [WerkzeugLauf.DATEI_REGELDATEN, WerkzeugLauf.DATEI_ABDRUECKE, WerkzeugLauf.DATEI_KENNUNGEN]:
		assert_str(str(erg.dateien.get(name, ""))).is_equal(_lesen(ORDNER.path_join(name)))
	# Nachtrag 2026-12-22 zu ADR-0004 Abschnitt 1: Die Darstellungsdatei der Küsten ist ebenfalls genau seine Ausgabe.
	assert_str(str(erg.darstellung_dateien.get(WerkzeugLauf.DATEI_KUESTEN, ""))).is_equal(_lesen(KUESTEN))


# Küsten im Export (Nachtrag 2026-12-22 zu ADR-0004 Abschnitt 1, Karte story-016): `darstellung/kuesten.json` gleicht der
# Quelle, und `Darstellung.kuesten()` liefert alle fünf Landmassen ohne Protokolleintrag.
func test_kuesten_sind_lesbar_und_gleichen_der_quelle() -> void:
	var roh: String = _lesen(KUESTEN)
	assert_str(roh).is_equal(_lesen(QUELLE.path_join(WerkzeugLauf.DATEI_KUESTEN)))
	var d: Darstellung = Darstellung.aus_text(_lesen(DARSTELLUNG), _befund().regeln.welt, "", roh)
	assert_array(d.kuesten_protokoll()).is_empty()
	var namen: Array[String] = []
	for u: Dictionary in d.kuesten():
		namen.append(u[Darstellung.UMRISS_NAME] as String)
		assert_bool((u[Darstellung.UMRISS_STUECKE] as Array).is_empty()).is_false()
	assert_array(namen).contains_exactly(["eurasien", "nordamerika", "suedamerika", "afrika", "australien"])


# Darstellung: weltkarte.json liegt unter darstellung/, ist die Kopie der Quelle, und der Leser
# findet für jeden Hafen eine Lage und für jedes Paar einen oder zwei Bögen ohne Darstellungsfehler.
func test_weltkarte_ist_lesbar_und_gleicht_der_quelle() -> void:
	var roh: String = _lesen(DARSTELLUNG)
	assert_str(roh).is_not_empty()
	assert_str(roh).is_equal(_lesen(QUELLE.path_join(WerkzeugLauf.DATEI_KARTE)))
	var welt: WeltLeser = _befund().regeln.welt
	var d: Darstellung = Darstellung.aus_text(roh, welt)
	assert_array(d.darstellungsfehler()).is_empty()
	assert_array(d.protokoll()).is_empty()
	for hafen: int in HAEFEN:
		assert_bool(d.hat_lage(hafen)).is_true()
	for paar: Vector2i in welt.distanz_paare():
		var n: int = d.boegen(paar.x, paar.y).size()
		assert_bool(n == 1 or n == 2).is_true()
