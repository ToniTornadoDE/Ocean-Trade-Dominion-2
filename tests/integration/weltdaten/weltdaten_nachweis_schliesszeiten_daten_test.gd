## Prüft die echten Dateien und die Quell-Scans der Schließzeiten des Nachweises (Story nachweis/001, AC-1 und AC-6; ADR-0013 V5).
## Liest Dateien und Quellen; die Prüfregeln des Laders stehen in `tests/unit/weltdaten/weltdaten_lader_nachweis_schliesszeiten_test.gd`.
extends GdUnitTestSuite

const REGELDATEN_PFAD: String = "res://assets/data/regeldaten/regeldaten.json"
const VORGABEN_PFAD: String = "res://assets/data/stellschrauben/vorgaben.json"
const AKTIV_PFAD: String = "res://assets/data/stellschrauben/stellschrauben.json"
const HALTEN: String = "schliessen_halten_ms"
const MAXIMUM: String = "schliessen_max_ms"
## Dateiendungen, die Schlüssel oder Dateinamen tragen können.
const ENDUNGEN: PackedStringArray = ["gd", "tscn", "tres", "cfg"]


func _text(pfad: String) -> String:
	return FileAccess.get_file_as_string(pfad)


func _daten(pfad: String) -> Dictionary:
	return JSON.parse_string(_text(pfad)) as Dictionary


# AC-1
func test_ac1_echte_dateien_tragen_400_1000_1600() -> void:
	for pfad: String in [VORGABEN_PFAD, AKTIV_PFAD]:
		var d: Dictionary = _daten(pfad)
		assert_str(d[HALTEN] as String).is_equal("400")
		assert_array(d[MAXIMUM] as Array).is_equal(["1000", "1600"])

	var b: LadeBefund = RegeldatenLader.new().laden(_text(REGELDATEN_PFAD), _text(VORGABEN_PFAD), _text(AKTIV_PFAD), "")

	assert_bool(b.ist_gueltig()).is_true()
	assert_array(b.protokoll).is_empty()
	assert_int(b.nachweis_schliesszeiten.halten_ms()).is_equal(400)
	assert_int(b.nachweis_schliesszeiten.max_ein_fenster_ms()).is_equal(1000)
	assert_int(b.nachweis_schliesszeiten.max_zwei_fenster_ms()).is_equal(1600)


# AC-6: Kern und Systeme kennen weder Objekt noch Schlüssel.
func test_ac6_scan_kern_und_systeme_kennen_das_objekt_nicht() -> void:
	for wurzel: String in ["res://src/kern", "res://src/systeme"]:
		for pfad: String in _dateien(wurzel):
			var text: String = _text(pfad)
			assert_bool(text.contains("NachweisSchliesszeiten") or text.contains(HALTEN) or text.contains(MAXIMUM)) \
					.override_failure_message(pfad).is_false()


# Die Schlüssel stehen nur in Lader, Schema und Wertobjekt (keine Lesesicht, kein Zustandsabschnitt).
func test_ac6_scan_schluessel_stehen_nur_im_lader_schema_und_wertobjekt() -> void:
	var erlaubt: PackedStringArray = ["res://src/welt/lader.gd", "res://src/welt/welt_schema.gd",
			"res://src/welt/nachweis_schliesszeiten.gd"]
	for pfad: String in _dateien("res://src"):
		var text: String = _text(pfad)
		if text.contains(HALTEN) or text.contains(MAXIMUM):
			assert_bool(erlaubt.has(pfad)).override_failure_message(pfad).is_true()


# Die Klasse-B-Dateien liest nur der Host. Kommentarzeilen (`#`) zählen nicht: Sie nennen die Dateien nur.
func test_ac6_scan_klasse_b_dateien_nur_im_host_gelesen() -> void:
	for pfad: String in _dateien("res://src"):
		for zeile: String in _text(pfad).split("\n"):
			if zeile.strip_edges().begins_with("#"):
				continue
			if zeile.contains("stellschrauben.json") or zeile.contains("stellschrauben/") or zeile.contains("vorgaben.json"):
				assert_bool(pfad.begins_with("res://src/host/")).override_failure_message(pfad).is_true()


func _dateien(wurzel: String) -> PackedStringArray:
	var liste: PackedStringArray = PackedStringArray()
	for datei: String in DirAccess.get_files_at(wurzel):
		if ENDUNGEN.has(datei.get_extension()):
			liste.append(wurzel.path_join(datei))
	for ordner: String in DirAccess.get_directories_at(wurzel):
		liste.append_array(_dateien(wurzel.path_join(ordner)))
	return liste
