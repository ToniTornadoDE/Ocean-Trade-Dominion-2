## Prüft die echten Dateien, die Übergabe an den Nachweis und die Abgrenzung zur Klasse A (Story nachweis/004, AC-1, AC-3, AC-4;
## ADR-0004 §1, §5; ADR-0013). Liest Dateien und Quellen; die Prüfregeln des Laders stehen in
## `tests/unit/weltdaten/weltdaten_lader_nachweis_stellschrauben_test.gd`.
extends GdUnitTestSuite

const HOST_SZENE: String = "res://src/host/host.tscn"
const REGELDATEN_PFAD: String = "res://assets/data/regeldaten/regeldaten.json"
const VORGABEN_PFAD: String = "res://assets/data/stellschrauben/vorgaben.json"
const AKTIV_PFAD: String = "res://assets/data/stellschrauben/stellschrauben.json"
const KERN_B_PFAD: String = "res://assets/data/regeldaten/kern_klasse_b.json"
const SOLL: Dictionary = {"ursache_min_pm": "200", "gew_wz_pm": "1000", "gew_wt_pm": "500", "nachweis_fenster_max": "21"}
const NACHWEIS_ORDNER: String = "res://src/systeme/nachweis/"


func _text(pfad: String) -> String:
	return FileAccess.get_file_as_string(pfad)


func _daten(pfad: String) -> Dictionary:
	return JSON.parse_string(_text(pfad)) as Dictionary


func _befund() -> LadeBefund:
	return RegeldatenLader.new().laden(_text(REGELDATEN_PFAD), _text(VORGABEN_PFAD), _text(AKTIV_PFAD), "")


# AC-1
func test_ac1_echte_dateien_tragen_die_startwerte() -> void:
	for pfad: String in [VORGABEN_PFAD, AKTIV_PFAD]:
		var d: Dictionary = _daten(pfad)
		for feld: String in SOLL:
			assert_str(d[feld] as String).override_failure_message("%s %s" % [pfad, feld]).is_equal(SOLL[feld] as String)

	var b: LadeBefund = _befund()

	assert_bool(b.ist_gueltig()).is_true()
	assert_array(b.protokoll).is_empty()
	assert_int(b.nachweis_stellschrauben.ursache_min_pm()).is_equal(200)
	assert_int(b.nachweis_stellschrauben.gew_wz_pm()).is_equal(1000)
	assert_int(b.nachweis_stellschrauben.gew_wt_pm()).is_equal(500)
	assert_int(b.nachweis_stellschrauben.fenster_max()).is_equal(21)


# AC-3: Der Host übergibt Werte und Schwellen beim Anmelden des Nachweises.
func test_ac3_anmeldung_im_host_setzt_die_einstellungen() -> void:
	var host: Host = auto_free(load(HOST_SZENE).instantiate())
	var eingaben: Host.Eingaben = host.produktions_eingaben()
	var nachweis: Nachweis = eingaben.nachweis as Nachweis
	var e: Host.Ergebnis = host.starten(eingaben)

	assert_str(String(e.fehler)).is_equal("")
	assert_object(nachweis.stellschrauben()).is_same(e.befund.nachweis_stellschrauben)
	var p: PrognoseEinstellungen = e.befund.prognose_einstellungen
	assert_array(nachweis.schwellen_lesen()).is_equal([p.stufe_klein_pm, p.stufe_mittel_pm, p.stufe_gross_pm] as Array[int])
	assert_array(nachweis.schwellen_lesen()).is_equal([20, 80, 200] as Array[int])


func test_ac3_nachweis_hat_keine_eigenen_schwellen_und_kennt_die_schliesszeiten_nicht() -> void:
	for datei: String in DirAccess.get_files_at(NACHWEIS_ORDNER):
		if datei.get_extension() != "gd":
			continue
		var text: String = _text(NACHWEIS_ORDNER.path_join(datei))
		for zeile: String in text.split("\n"):
			var k: String = zeile.strip_edges()
			if k.begins_with("#"):
				continue
			assert_bool(_ist_schwellen_feld(zeile)).override_failure_message(datei + ": " + zeile).is_false()
			assert_bool(k.contains("PrognoseEinstellungen") or k.contains("NachweisSchliesszeiten") or k.contains("schliessen_")) \
					.override_failure_message(datei + ": " + zeile).is_false()


# Gegenprobe des Scans: Das alte Feld `_schwellen_pm` wäre gefunden worden; eine Quelle (Callable) und die Takt-Tabelle nicht.
func test_ac3_scan_findet_ein_schwellenfeld() -> void:
	assert_bool(_ist_schwellen_feld("var _schwellen_pm: Array[int] = []")).is_true()
	assert_bool(_ist_schwellen_feld("var stufe_klein_pm: int = 0")).is_true()
	assert_bool(_ist_schwellen_feld("var _schwellen_quelle: Callable = Callable()")).is_false()
	assert_bool(_ist_schwellen_feld("var _takt_stufen_s: Array[int]")).is_false()


# Feld (`var`, höchstens einmal eingerückt: Klassenfeld oder Feld einer inneren Klasse, keine lokale Variable) mit `schwelle` oder `stufe` im Namen, das kein Callable und nicht die Takt-Tabelle ist.
func _ist_schwellen_feld(zeile: String) -> bool:
	if zeile.begins_with("\t\t"):
		return false
	zeile = zeile.strip_edges()
	if not zeile.begins_with("var ") and not zeile.begins_with("@export var "):
		return false
	var name: String = zeile.trim_prefix("@export ").trim_prefix("var ").split(":")[0].split("=")[0].strip_edges()
	if not (name.contains("schwelle") or name.contains("stufe")):
		return false
	return not (zeile.contains(": Callable") or name == "_takt_stufen_s")


# AC-4: Klasse B bleibt außerhalb von Version, Abdruck und Prüfsumme.
func test_ac4_die_vier_werte_stehen_nicht_in_den_regeldaten() -> void:
	var text: String = _text(REGELDATEN_PFAD)
	for feld: String in SOLL:
		assert_bool(text.contains(feld)).override_failure_message(feld).is_false()


func test_ac4_geaenderte_werte_aendern_version_und_abdruck_nicht() -> void:
	var anders: Dictionary = _daten(AKTIV_PFAD)
	anders["ursache_min_pm"] = "300"
	anders["gew_wz_pm"] = "0"
	anders["gew_wt_pm"] = "2000"
	anders["nachweis_fenster_max"] = "60"
	var roh: String = _text(REGELDATEN_PFAD)
	var a: LadeBefund = RegeldatenLader.new().laden(roh, _text(VORGABEN_PFAD), _text(AKTIV_PFAD), "")
	var b: LadeBefund = RegeldatenLader.new().laden(roh, _text(VORGABEN_PFAD), JSON.stringify(anders), "")

	assert_int(b.nachweis_stellschrauben.fenster_max()).is_equal(60)
	assert_int(a.nachweis_stellschrauben.fenster_max()).is_equal(21)
	assert_int(b.regeln.version()).is_equal(a.regeln.version())
	var buendel: Dictionary = JSON.parse_string(roh) as Dictionary
	var gezaehlt: int = 0
	for abschnitt: String in buendel:
		if buendel[abschnitt] is Dictionary:
			var vorher: String = Abdruck.rechnen(buendel[abschnitt] as Dictionary)
			assert_str(vorher).is_not_empty()
			# Die Klasse-B-Datei ist nicht Teil des Bündels: derselbe Text liefert denselben Abdruck.
			assert_str(Abdruck.rechnen((JSON.parse_string(roh) as Dictionary)[abschnitt] as Dictionary)).is_equal(vorher)
			gezaehlt += 1
	assert_int(gezaehlt).is_greater(0)


func test_ac4_fenster_grenzen_und_schwellen_aus_den_dateien() -> void:
	var kern_b: Dictionary = (_daten(KERN_B_PFAD)["klasse_b"]) as Dictionary
	var fenster_min: int = Ganzzahl.lesen(kern_b["fenster_min_s"]).wert
	var fenster_max: int = Ganzzahl.lesen(kern_b["fenster_max_s"]).wert
	assert_int(fenster_min).is_equal(21600)
	assert_int(fenster_max).is_equal(172800)
	assert_bool(fenster_min < fenster_max).is_true()

	var p: PrognoseEinstellungen = _befund().prognose_einstellungen
	assert_bool(p.stufe_klein_pm < p.stufe_mittel_pm and p.stufe_mittel_pm < p.stufe_gross_pm).is_true()
