## Prüft Hauptlauf und Aufrufoptionen des Bauwerkzeugs (Weltdaten Story 022, GDD AC-05,
## ADR-0004 Abschnitt 7). Die Datei-Tests laufen über `WerkzeugLauf.starten` mit Ordnern unter
## `user://`, also derselben Eingabe wie `bauen.gd`.
extends GdUnitTestSuite

const WURZEL: String = "user://bau_lauf_test"

var _zaehler: int = 0


func after() -> void:
	_loeschen(WURZEL)


func _loeschen(ordner: String) -> void:
	for d: String in DirAccess.get_directories_at(ordner):
		_loeschen(ordner.path_join(d))
	for f: String in DirAccess.get_files_at(ordner):
		DirAccess.remove_absolute(ordner.path_join(f))
	DirAccess.remove_absolute(ordner)


# Schreibt die Quelle in einen frischen Ordner und liefert [quelle, ziel].
func _vorbereiten(texte: Dictionary) -> Array[String]:
	_zaehler += 1
	var basis: String = WURZEL.path_join(str(_zaehler))
	var quelle: String = basis.path_join("quelle")
	var ziel: String = basis.path_join("ziel")
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(quelle))
	for name: String in texte.keys():
		var f: FileAccess = FileAccess.open(quelle.path_join(name), FileAccess.WRITE)
		f.store_string(texte[name] as String)
		f.close()
	return [quelle, ziel]


func _lauf(texte: Dictionary, optionen: Array[String]) -> Array:
	var pfade: Array[String] = _vorbereiten(texte)
	var args: PackedStringArray = ["--quelle=" + pfade[0], "--ziel=" + pfade[1]]
	args.append_array(PackedStringArray(optionen))
	return [WerkzeugLauf.starten(args), pfade[1]]


func _ziel_leer(ziel: String) -> bool:
	return not FileAccess.file_exists(ziel.path_join("regeldaten.json")) \
		and not FileAccess.file_exists(ziel.path_join("abdruecke.json")) \
		and not FileAccess.file_exists(ziel.path_join("kennungen.json")) \
		and not FileAccess.file_exists(_darstellung(ziel).path_join("kuesten.json"))


# Ordner der Darstellungs-Ausgabe ohne Option `--darstellung`: Geschwister `darstellung` des Zielordners.
func _darstellung(ziel: String) -> String:
	return ziel.get_base_dir().path_join("darstellung")


func _hat(erg: WerkzeugLauf.LaufErgebnis, teil: String) -> bool:
	for v: String in erg.verstoesse:
		if v.contains(teil):
			return true
	return false


# AC 1: jeder Wert 140 bis 229 bricht ab, mit jeder Option. Das Band verletzt nur 140-169, die
# Dreiecksregel (Umwegsumme 140) jeden Wert über 140; 170-229 bricht allein an der Dreiecksregel.
func test_u_140_bis_229_bricht_mit_jeder_option_ab() -> void:
	var optionssaetze: Array = [[], ["--nur-pruefen"], ["--konstanten=" + WerkzeugKonstanten.PFAD]]
	for optionen: Array in optionssaetze:
		for d: int in range(140, 230):
			var typisiert: Array[String] = []
			typisiert.assign(optionen)
			var r: Array = _lauf(GeometrieU.quelle(d), typisiert)
			var erg: WerkzeugLauf.LaufErgebnis = r[0]
			var kontext: String = "d=%d Optionen=%s" % [d, str(optionen)]
			assert_int(erg.exit_code()).override_failure_message("Exit 0 bei " + kontext).is_equal(1)
			assert_bool(_hat(erg, "Toleranzband")).override_failure_message("Band bei " + kontext).is_equal(d < 170)
			assert_bool(_hat(erg, "Dreiecksregel")).override_failure_message("Dreieck bei " + kontext).is_equal(d > 140)
			assert_bool(_ziel_leer(r[1] as String)).override_failure_message("Datei geschrieben bei " + kontext).is_true()


# AC 2: gültiger Katalog (d12 = 140 ist Band-Verstoß; gültig ist das Band ab 170 mit Dreieck <= 140 nie)
# daher gültiger Katalog mit geraden Bögen auf allen Paaren.
func _gueltig() -> Dictionary:
	var t: Dictionary = GeometrieU.quelle(140)
	var karte: Dictionary = JSON.parse_string(t["weltkarte.json"] as String) as Dictionary
	var d: Array = karte["distanzen"] as Array
	(d[0] as Dictionary)["boegen"] = [{
		"a": {"x": "100", "y": "100"}, "k": {"x": "100", "y": "100"}, "b": {"x": "100", "y": "240"}}]
	t["weltkarte.json"] = JSON.stringify(karte)
	return t


func test_gueltiger_katalog_schreibt_drei_dateien_und_endet_mit_0() -> void:
	var r: Array = _lauf(_gueltig(), [])
	var erg: WerkzeugLauf.LaufErgebnis = r[0]
	assert_array(erg.verstoesse).is_empty()
	assert_int(erg.exit_code()).is_equal(0)
	assert_bool(erg.geschrieben).is_true()
	var ziel: String = r[1]
	var mantel: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(ziel.path_join("regeldaten.json"))) as Dictionary
	assert_str(mantel["regeldaten_version"] as String).is_equal("1")
	assert_str(((mantel["welt"] as Dictionary)["abdruck"]) as String).has_length(64)
	assert_bool(FileAccess.file_exists(ziel.path_join("abdruecke.json"))).is_true()
	var kenn: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(ziel.path_join("kennungen.json"))) as Dictionary
	assert_str((((kenn["kennungen"] as Dictionary)["hafen"] as Dictionary)["3"]) as String).is_equal("aktiv")


func test_nur_pruefen_schreibt_nichts() -> void:
	var r: Array = _lauf(_gueltig(), ["--nur-pruefen"])
	assert_int((r[0] as WerkzeugLauf.LaufErgebnis).exit_code()).is_equal(0)
	assert_bool(_ziel_leer(r[1] as String)).is_true()


func test_zweiter_lauf_mit_gleichen_daten_besteht_und_geaenderte_daten_brechen_ab() -> void:
	var pfade: Array[String] = _vorbereiten(_gueltig())
	var args: PackedStringArray = ["--quelle=" + pfade[0], "--ziel=" + pfade[1]]
	assert_int(WerkzeugLauf.starten(args).exit_code()).is_equal(0)
	assert_int(WerkzeugLauf.starten(args).exit_code()).is_equal(0)
	# Gleiche Version, anderer Inhalt: Versionssprung nötig, keine Datei ändert sich.
	var vorher: String = FileAccess.get_file_as_string(pfade[1].path_join("regeldaten.json"))
	var quelle: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(pfade[0].path_join("regeldaten_quelle.json"))) as Dictionary
	((quelle["welt"] as Dictionary)["schiffsklassen"] as Array)[0]["kapazitaet"] = "101"
	var f: FileAccess = FileAccess.open(pfade[0].path_join("regeldaten_quelle.json"), FileAccess.WRITE)
	f.store_string(JSON.stringify(quelle))
	f.close()
	var erg: WerkzeugLauf.LaufErgebnis = WerkzeugLauf.starten(args)
	assert_int(erg.exit_code()).is_equal(1)
	assert_bool(_hat(erg, "Version erhöhen")).is_true()
	assert_str(FileAccess.get_file_as_string(pfade[1].path_join("regeldaten.json"))).is_equal(vorher)


# AC 3: Ausgabe nennt dreiecke_geprueft, Warnungen, nicht gelaufene Stufen.
func test_ausgabe_nennt_dreiecke_warnungen_und_stufen() -> void:
	var t: Dictionary = _gueltig()
	# Überlauf-Warnung: Kontrollpunkt von 1-3 hinter Hafen 1 auf der Geraden.
	var karte: Dictionary = JSON.parse_string(t["weltkarte.json"] as String) as Dictionary
	((karte["distanzen"] as Array)[1] as Dictionary)["boegen"] = [{
		"a": {"x": "100", "y": "100"}, "k": {"x": "100", "y": "90"}, "b": {"x": "100", "y": "170"}}]
	t["weltkarte.json"] = JSON.stringify(karte)
	var r: Array = _lauf(t, [])
	var erg: WerkzeugLauf.LaufErgebnis = r[0]
	assert_int(erg.exit_code()).is_equal(0)
	assert_int(erg.dreiecke_geprueft).is_equal(3)
	assert_int(erg.warnungen.size()).is_equal(1)
	var text: String = "\n".join(erg.ausgabe())
	assert_str(text).contains("dreiecke_geprueft: 3")
	assert_str(text).contains("WARNUNG: Überlauf")
	for stufe: int in range(1, 6):
		assert_str(text).contains("NICHT GELAUFEN: Stufe %d" % stufe)


# Offene Punkte aus Reviews: Wertebereich der Distanz.
func test_distanz_ausserhalb_30_bis_1000_bricht_ab() -> void:
	for d: int in [29, 1001]:
		var t: Dictionary = _gueltig()
		var q: Dictionary = JSON.parse_string(t["regeldaten_quelle.json"] as String) as Dictionary
		(((q["welt"] as Dictionary)["distanzen"] as Array)[0] as Dictionary)["distanz"] = str(d)
		t["regeldaten_quelle.json"] = JSON.stringify(q)
		var erg: WerkzeugLauf.LaufErgebnis = (_lauf(t, [])[0] as WerkzeugLauf.LaufErgebnis)
		assert_bool(_hat(erg, "außerhalb 30 bis 1000")).override_failure_message("d=%d" % d).is_true()


# Offene Punkte aus Reviews: Umriss wird vorher angenommen; Verstoß nennt die Landmasse.
func test_offener_umriss_bricht_ab_und_nennt_die_landmasse() -> void:
	var t: Dictionary = _gueltig()
	var p: Callable = func(x: int, y: int) -> Dictionary: return {"x": str(x), "y": str(y)}
	var stueck: Dictionary = {"a": p.call(300, 300), "k": p.call(310, 300), "b": p.call(320, 300)}
	t["kuesten.json"] = JSON.stringify({"umrisse": [{"name": "Offenland", "stuecke": [stueck]}]})
	var erg: WerkzeugLauf.LaufErgebnis = (_lauf(t, [])[0] as WerkzeugLauf.LaufErgebnis)
	assert_int(erg.exit_code()).is_equal(1)
	assert_bool(_hat(erg, "Offenland")).is_true()


func test_bogenverstoss_knick_und_land_brechen_ab() -> void:
	var t: Dictionary = _gueltig()
	var karte: Dictionary = JSON.parse_string(t["weltkarte.json"] as String) as Dictionary
	# Zwei Bögen mit Knick 90 Grad am Verbindungspunkt (150,170).
	((karte["distanzen"] as Array)[0] as Dictionary)["boegen"] = [
		{"a": {"x": "100", "y": "100"}, "k": {"x": "120", "y": "170"}, "b": {"x": "150", "y": "170"}},
		{"a": {"x": "150", "y": "170"}, "k": {"x": "150", "y": "200"}, "b": {"x": "100", "y": "240"}}]
	t["weltkarte.json"] = JSON.stringify(karte)
	var erg: WerkzeugLauf.LaufErgebnis = (_lauf(t, [])[0] as WerkzeugLauf.LaufErgebnis)
	assert_bool(_hat(erg, "Knick: Paar 1-2")).is_true()
	# Land: Rechteck quer über Paar 1-3 (x 80 bis 120, y 120 bis 150).
	var t2: Dictionary = _gueltig()
	var s: Callable = func(a: Vector2i, b: Vector2i) -> Dictionary:
		var m: Vector2i = (a + b) / 2
		return {"a": {"x": str(a.x), "y": str(a.y)}, "k": {"x": str(m.x), "y": str(m.y)}, "b": {"x": str(b.x), "y": str(b.y)}}
	var e: Array[Vector2i] = [Vector2i(80, 120), Vector2i(120, 120), Vector2i(120, 150), Vector2i(80, 150)]
	var stuecke: Array = []
	for i: int in 4:
		stuecke.append(s.call(e[i], e[(i + 1) % 4]))
	t2["kuesten.json"] = JSON.stringify({"umrisse": [{"name": "Insel", "stuecke": stuecke}]})
	var erg2: WerkzeugLauf.LaufErgebnis = (_lauf(t2, [])[0] as WerkzeugLauf.LaufErgebnis)
	assert_bool(_hat(erg2, "Land: Paar 1-2")).is_true()


func test_unbekannte_option_und_fehlende_quelle_brechen_ab() -> void:
	var r: Array = _lauf(_gueltig(), ["--unsinn"])
	assert_int((r[0] as WerkzeugLauf.LaufErgebnis).exit_code()).is_equal(1)
	var erg: WerkzeugLauf.LaufErgebnis = WerkzeugLauf.starten(["--quelle=user://gibt_es_nicht", "--ziel=user://x"])
	assert_int(erg.exit_code()).is_equal(1)


# Nachtrag 2026-12-22 zu ADR-0004 Abschnitt 1 (Karte story-016): Der bestandene Lauf schreibt die geprüften Umrisse als
# `kuesten.json` in den Darstellungsordner (Standard: Geschwister `darstellung` des Zielordners), Text gleich der Quelle.
func test_gueltiger_lauf_schreibt_kuesten_json_in_den_darstellungsordner() -> void:
	var t: Dictionary = _gueltig()
	t["kuesten.json"] = JSON.stringify({"umrisse": [_insel("Fernland", 300, 600)]})
	var r: Array = _lauf(t, [])
	var erg: WerkzeugLauf.LaufErgebnis = r[0]
	assert_int(erg.exit_code()).is_equal(0)
	var ziel: String = r[1]
	var pfad: String = _darstellung(ziel).path_join("kuesten.json")
	assert_bool(FileAccess.file_exists(pfad)).is_true()
	assert_str(FileAccess.get_file_as_string(pfad)).is_equal(t["kuesten.json"] as String)
	assert_str(str(erg.darstellung_dateien.get(WerkzeugLauf.DATEI_KUESTEN, ""))).is_equal(t["kuesten.json"] as String)
	# Die Darstellungsdatei steht nicht unter den drei Regeldaten-Dateien und nicht im Zielordner.
	assert_bool(erg.dateien.has(WerkzeugLauf.DATEI_KUESTEN)).is_false()
	assert_bool(FileAccess.file_exists(ziel.path_join("kuesten.json"))).is_false()


func test_option_darstellung_setzt_den_ordner_der_kuesten() -> void:
	var pfade: Array[String] = _vorbereiten(_gueltig())
	var eigener: String = pfade[1].get_base_dir().path_join("eigene_darstellung")
	var erg: WerkzeugLauf.LaufErgebnis = WerkzeugLauf.starten(
			["--quelle=" + pfade[0], "--ziel=" + pfade[1], "--darstellung=" + eigener])
	assert_int(erg.exit_code()).is_equal(0)
	assert_bool(FileAccess.file_exists(eigener.path_join("kuesten.json"))).is_true()
	assert_bool(FileAccess.file_exists(_darstellung(pfade[1]).path_join("kuesten.json"))).is_false()


# Atomar: Bei einem Verstoß (hier ein offener Umriss) und mit `--nur-pruefen` entsteht auch keine `kuesten.json`.
func test_verstoss_und_nur_pruefen_schreiben_keine_kuesten() -> void:
	var t: Dictionary = _gueltig()
	var p: Callable = func(x: int, y: int) -> Dictionary: return {"x": str(x), "y": str(y)}
	var offen: Dictionary = {"name": "Offenland", "stuecke": [{"a": p.call(300, 300), "k": p.call(310, 300), "b": p.call(320, 300)}]}
	t["kuesten.json"] = JSON.stringify({"umrisse": [offen]})
	var r: Array = _lauf(t, [])
	assert_int((r[0] as WerkzeugLauf.LaufErgebnis).exit_code()).is_equal(1)
	assert_bool(_ziel_leer(r[1] as String)).is_true()
	assert_bool((r[0] as WerkzeugLauf.LaufErgebnis).darstellung_dateien.is_empty()).is_true()
	var r2: Array = _lauf(_gueltig(), ["--nur-pruefen"])
	assert_int((r2[0] as WerkzeugLauf.LaufErgebnis).exit_code()).is_equal(0)
	assert_bool(_ziel_leer(r2[1] as String)).is_true()


# Geschlossenes Viereck mit geraden Kanten um (x, y), Kantenlänge 20 dp, fern von allen Bögen der Fixture.
func _insel(name: String, x: int, y: int) -> Dictionary:
	var e: Array[Vector2i] = [Vector2i(x, y), Vector2i(x + 20, y), Vector2i(x + 20, y + 20), Vector2i(x, y + 20)]
	var stuecke: Array = []
	for i: int in 4:
		var a: Vector2i = e[i]
		var b: Vector2i = e[(i + 1) % 4]
		var m: Vector2i = (a + b) / 2
		stuecke.append({"a": {"x": str(a.x), "y": str(a.y)}, "k": {"x": str(m.x), "y": str(m.y)},
				"b": {"x": str(b.x), "y": str(b.y)}})
	return {"name": name, "stuecke": stuecke}
