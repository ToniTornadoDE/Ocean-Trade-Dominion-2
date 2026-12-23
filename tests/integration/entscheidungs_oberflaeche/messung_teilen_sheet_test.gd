## Test-Messung Story 011: Sheet „Messung teilen“ in der echten Szene `oberflaeche.tscn` (GDD `test-messung.md` Regeln 11
## und 12, UI Requirements; Variante A: zwei Einträge wie „Exportieren“; ADR-0009 §13). Der Host ist der Test.
extends GdUnitTestSuite

const SZENE: String = "res://src/anzeige/oberflaeche/oberflaeche.tscn"
const MELDUNGEN: String = "res://assets/data/darstellung/spielstand_meldungen.json"
const DATEINAME: String = "otd-messung-2026-12-23.json"
const TEXT_FLAECHE: int = PlattformPort.TIPPFLAECHE_MESSUNG_TEXT
const DATEI_FLAECHE: int = PlattformPort.TIPPFLAECHE_MESSUNG_DATEI


## Lesesicht, die immer „gesichert“ meldet.
class GesichertSicht extends SpielstandLesesicht:
	func _status() -> SpeicherStatus.Wert:
		return SpeicherStatus.Wert.GESICHERT


var _o: Oberflaeche
var _p: FestePlattform
var _lwme: String = ""
var _bild: SubViewport


func before_test() -> void:
	_lwme = "{\"fmt\":1,\"person\":\"a1b2c3d4\"" + ",\"x\":[1,2,3]".repeat(400) + "}"
	_bild = auto_free(SubViewport.new())
	_bild.size = Vector2i(390, 844)
	add_child(_bild)
	var umgebung := SpeicherUmgebung.new(FakeAdapter.new(), AuftragsZaehler.new())
	umgebung.pruefen()
	var sicht := GesichertSicht.new(umgebung, null, KernStatus.new())
	sicht.messung_aktiv = true
	_o = load(SZENE).instantiate() as Oberflaeche
	_bild.add_child(_o)
	_o.set_process(false)
	_o.einrichten(EoFakeLs.new(), EoFakeKern.new(), EoFakePrognose.new(), auto_free(EoFakeKarte.new()),
			func(k: StringName) -> String: return String(k), EoFakeLs.brennpunkte_lesen,
			OberflaecheMasse.aus_text(FileAccess.get_file_as_string(HostOberflaeche.PFAD_MASSE)), sicht, null,
			SpielstandMeldungenWerte.aus_text(FileAccess.get_file_as_string(MELDUNGEN)))
	_o.messung_werte_setzen(MessungTeilenWerte.aus_text(FileAccess.get_file_as_string(MessungTeilenWerte.DATEI)))
	_p = auto_free(FestePlattform.new())
	_o.plattform_verbinden(_p, func(k: StringName) -> String: return String(k))
	_o.spielstand_inhalt = func(kennung: int) -> PackedByteArray: return ("inhalt %d" % kennung).to_utf8_buffer()


# UI Requirements: Satz, Vorschau des Anfangs, zuerst der Text, dann die Datei; kein „Schließen“
func test_das_sheet_zeigt_satz_vorschau_und_zwei_eintraege() -> void:
	_o.spielstand_messung_zeigen(DATEINAME, _lwme)
	await _layout()

	assert_that(_o.offene_oberflaeche()).is_equal(EoSpielstandSheets.MESSUNG)
	assert_str(_label("Titel").text).is_equal("Messung teilen")
	assert_str(_label("Zeile0").text).is_equal(
			"Für die Testauswertung. Enthält Besuchszeiten und Prognose-Vergleiche, keinen Spielstand.")
	var vorschau: Label = _label("Vorschau")
	assert_bool(_lwme.begins_with(vorschau.text)).is_true()
	assert_int(vorschau.text.length()).is_between(100, 1000)
	assert_int(vorschau.max_lines_visible).is_equal(6)
	assert_int(vorschau.get_visible_line_count()).is_equal(6)
	assert_str(_knopf("Text").text).is_equal("Als Text kopieren ›\nin die Zwischenablage")
	assert_str(_knopf("Datei").text).is_equal("Datei teilen ›\n" + DATEINAME)
	assert_float(_knopf("Text").get_global_rect().end.y).is_less_equal(_knopf("Datei").global_position.y)
	assert_array(_knoepfe()).contains_exactly_in_any_order(["Text", "Datei"])


# UI Requirements „Vorschau der ersten Zeilen“ und Oberflächen Regel 25: Auf jedem Bild und in jeder Textgröße ist etwas von
# der Vorschau zu sehen, und Titel und beide Einträge liegen im Bild. Was nicht passt, scrollt.
func test_vorschau_sichtbar_und_blatt_im_bild(groesse: Vector2i, prozent: int, safe_u: float, test_parameters := [
		[Vector2i(390, 844), 100, 0.0], [Vector2i(390, 844), 200, 0.0], [Vector2i(390, 667), 200, 34.0],
		[Vector2i(320, 568), 100, 0.0], [Vector2i(320, 568), 200, 0.0]]) -> void:
	_bild.size = groesse
	_p.lage_setzen(PlattformLage.new({&"safe_u": safe_u}))
	await _layout()
	var stufen: DarstellungSheet.Werte = DarstellungSheet.Werte.aus_text(
			FileAccess.get_file_as_string(HostOberflaeche.PFAD_DARSTELLUNG))
	var geraete: GeraeteEinstellungen = GeraeteEinstellungen.new(_p, stufen.textgroesse_stufen)
	geraete.textgroesse_waehlen(prozent)
	_o.geraete_setzen(geraete)
	_o.spielstand_messung_zeigen(DATEINAME, _lwme)
	await _layout()

	var rahmen := Rect2(Vector2.ZERO, groesse)
	for k: Control in [_label("Titel"), _knopf("Text"), _knopf("Datei")]:
		assert_bool(rahmen.encloses(k.get_global_rect())).override_failure_message(
				"%s %s ragt aus dem Bild %s" % [k.name, k.get_global_rect(), rahmen]).is_true()
	var vorschau: Label = _label("Vorschau")
	assert_int(vorschau.get_visible_line_count()).is_equal(6)
	var rolle: RollBereich = RollBereich.in_blatt(_o.inhalt_knoten())
	assert_object(rolle).is_not_null()
	if rolle.inhalt().size.y > rolle.size.y + 1.0 and rolle.size.y > rolle.mindest + 1.0:
		# Scrollt das Blatt, nutzt es die ganze erlaubte Höhe; nur mit der Mindesthöhe der Rolle wächst es darüber hinaus.
		assert_float(_sheet().get_global_rect().position.y).is_equal_approx(
				float(groesse.y) - safe_u - _o.stapel().grenzen().x, 1.0)
	rolle.scroll_vertical = 100000
	await _layout()
	assert_float(rolle.get_global_rect().intersection(vorschau.get_global_rect()).size.y).is_greater_equal(
			float(vorschau.get_line_height()))


# Regel 25: Nach „Kopiert“ zeichnet das Blatt neu und behält Höhe und Platz; ohne neue Vorgabe wüchse es auf 320 × 568 bei
# 200 % oben aus dem Bild.
func test_das_blatt_behaelt_nach_kopiert_seine_hoehe(groesse: Vector2i, prozent: int, test_parameters := [
		[Vector2i(393, 852), 100], [Vector2i(393, 852), 200], [Vector2i(320, 568), 100], [Vector2i(320, 568), 200]]) -> void:
	await _bild_setzen(groesse, prozent)
	_o.leiste().kontor_getippt.emit()
	await _layout()
	_o.spielstand_aus_kontor()
	await _layout()
	_o.spielstand_messung_zeigen(DATEINAME, _lwme)
	await _layout()
	await _layout()
	var vorher: float = RollBereich.in_blatt(_o.inhalt_knoten()).size.y

	_o.spielstand_messung_melden(EoSpielstandSheets.ERGEBNIS_TEXT)
	await _layout()
	await _layout()

	assert_str(_knopf("Text").text).ends_with("Kopiert")
	assert_float(RollBereich.in_blatt(_o.inhalt_knoten()).size.y).is_equal_approx(vorher, 1.0)
	assert_float(_sheet().get_global_rect().position.y).is_greater_equal(0.0)


# Oberflächen Regel 25: In jeder Textgröße steht der ganze Text beider Einträge im Kasten, auch der umbrochene Dateiname.
func test_eintraege_zeigen_ihren_ganzen_text(groesse: Vector2i, prozent: int, test_parameters := [
		[Vector2i(393, 852), 100], [Vector2i(393, 852), 200], [Vector2i(320, 568), 100], [Vector2i(320, 568), 200]]) -> void:
	await _bild_setzen(groesse, prozent)
	_o.spielstand_messung_zeigen(DATEINAME, _lwme)
	await _layout()

	for n: String in ["Text", "Datei"]:
		_text_passt(_knopf(n))


# Regel 25: Im Menü Spielstand bleiben Titel und Untertitel in ihrem Kasten und überdecken keinen anderen Eintrag.
func test_menue_untertitel_bleibt_im_kasten(groesse: Vector2i, prozent: int, test_parameters := [
		[Vector2i(393, 852), 100], [Vector2i(393, 852), 200], [Vector2i(320, 568), 100], [Vector2i(320, 568), 200]]) -> void:
	await _bild_setzen(groesse, prozent)
	_o.leiste().kontor_getippt.emit()
	_o.spielstand_aus_kontor()
	await _layout()

	var k: Button = _knopf("messung_teilen")
	assert_object(k).is_not_null()
	for n: String in ["Titel", "Untertitel"]:
		var l: Label = k.get_node("Zeilen/" + n)
		assert_bool(k.get_global_rect().grow(0.5).encloses(l.get_global_rect())).override_failure_message(
				"%s %s ragt aus %s" % [n, l.get_global_rect(), k.get_global_rect()]).is_true()


# Säule 2: Die Bedienung liegt im unteren Drittel
func test_beide_eintraege_liegen_im_unteren_drittel_mit_treffer_48() -> void:
	_o.spielstand_messung_zeigen(DATEINAME, _lwme)
	await _layout()

	for n: String in ["Text", "Datei"]:
		assert_float(_knopf(n).get_global_rect().position.y).is_greater_equal(844.0 * 2.0 / 3.0 - 8.0)
		assert_float(_knopf(n).size.y).is_greater_equal(48.0)


# AC-23: Außerhalb von Vorschau und Dateiname steht keine Zahl und kein Prozentzeichen, auch nicht nach dem Kopieren
func test_ac23_keine_zahl_und_keine_quote_ausserhalb_der_vorschau() -> void:
	_o.spielstand_messung_zeigen(DATEINAME, _lwme)
	_o.spielstand_messung_melden(EoSpielstandSheets.ERGEBNIS_TEXT)
	await _layout()

	var texte: String = ""
	for l: Node in _sheet().find_children("*", "Label", true, false):
		if l.name != &"Vorschau" and (l as Label).is_visible_in_tree():
			texte += (l as Label).text
	for n: String in ["Text", "Datei"]:
		texte += _knopf(n).text
	assert_object(RegEx.create_from_string("[0-9%]").search(texte.replace(DATEINAME, ""))).is_null()


# AC-24: Tippflächen mit dem Inhalt des Hosts; die Datei trägt den Dateinamen
func test_ac24_ueber_beiden_eintraegen_liegt_eine_tippflaeche() -> void:
	_o.spielstand_messung_zeigen(DATEINAME, _lwme)
	await _layout()

	assert_array(_p.tippflaechen().keys()).contains_exactly_in_any_order([TEXT_FLAECHE, DATEI_FLAECHE])
	var t: Dictionary = _p.tippflaechen()[TEXT_FLAECHE]
	var d: Dictionary = _p.tippflaechen()[DATEI_FLAECHE]
	assert_that(t[&"art"]).is_equal(PlattformPort.TIPP_TEXT_KOPIEREN)
	assert_that(d[&"art"]).is_equal(PlattformPort.TIPP_DATEI_SICHERN)
	assert_str(str(d[&"beschriftung"])).is_equal(DATEINAME)
	assert_that(t[&"rechteck"]).is_equal(_knopf("Text").get_global_rect())
	assert_that(d[&"rechteck"]).is_equal(_knopf("Datei").get_global_rect())
	assert_str((t[&"inhalt"] as PackedByteArray).get_string_from_utf8()).is_equal("inhalt %d" % TEXT_FLAECHE)


func test_kopiert_steht_in_der_unterzeile_mit_kerbe() -> void:
	_o.spielstand_messung_zeigen(DATEINAME, _lwme)
	_o.spielstand_messung_melden(EoSpielstandSheets.ERGEBNIS_TEXT)

	assert_str(_knopf("Text").text).is_equal("Als Text kopieren ›\nKopiert")
	assert_bool(_knopf("Text").has_node("Kerbe")).is_true()
	assert_bool(_knopf("Datei").has_node("Kerbe")).is_false()

	_o.spielstand_messung_melden(EoSpielstandSheets.ERGEBNIS_DATEI)
	assert_str(_knopf("Datei").text).is_equal("Datei teilen ›\nGesichert als Datei")
	assert_str(_knopf("Text").text).contains("in die Zwischenablage")


# Ohne Tippfläche kommt der Tipp in Godot an: Dort geht weder Kopieren noch Teilen
func test_ohne_tippflaeche_meldet_der_knopf_nicht_geklappt() -> void:
	for n: String in ["Text", "Datei"]:
		_o.spielstand_messung_zeigen(DATEINAME, _lwme)
		assert_str(_kopftext()).not_contains("nicht geklappt")
		_knopf(n).pressed.emit()
		assert_str(_kopftext()).contains("nicht geklappt")


# Ein spätes Ergebnis des Exports ändert „Messung teilen“ nicht und umgekehrt
func test_ergebnisse_gelten_nur_fuer_ihr_sheet() -> void:
	_o.spielstand_messung_zeigen(DATEINAME, _lwme)
	_o.spielstand_export_melden(EoSpielstandSheets.ERGEBNIS_TEXT)
	assert_bool(_knopf("Text").has_node("Kerbe")).is_false()

	_o.schliessen()
	_o.spielstand_export_zeigen("otd.otd", false, 10, 0, 0)
	_o.spielstand_messung_melden(EoSpielstandSheets.ERGEBNIS_TEXT)
	assert_bool(_knopf("Text").has_node("Kerbe")).is_false()


func _bild_setzen(groesse: Vector2i, prozent: int) -> void:
	_bild.size = groesse
	await _layout()
	var stufen: DarstellungSheet.Werte = DarstellungSheet.Werte.aus_text(
			FileAccess.get_file_as_string(HostOberflaeche.PFAD_DARSTELLUNG))
	var geraete: GeraeteEinstellungen = GeraeteEinstellungen.new(_p, stufen.textgroesse_stufen)
	geraete.textgroesse_waehlen(prozent)
	_o.geraete_setzen(geraete)


# Jede Zeile passt in die Breite, und der Kasten fasst alle Zeilen. Geprüft wird der gesetzte Umbruch: Den automatischen
# der Schaltfläche zählt der Web-Build nicht in ihre Höhe (Bild vom 2026-12-23), headless schon.
func _text_passt(b: Button) -> void:
	var rand: Vector2 = b.get_theme_stylebox(&"normal").get_minimum_size()
	var schrift: Font = b.get_theme_font(&"font")
	var groesse: int = b.get_theme_font_size(&"font_size")
	var zeilen: PackedStringArray = b.text.split("\n")
	for z: String in zeilen:
		assert_float(schrift.get_string_size(z, HORIZONTAL_ALIGNMENT_LEFT, -1, groesse).x).override_failure_message(
				"%s: „%s“ ist breiter als der Kasten" % [b.name, z]).is_less_equal(b.size.x - rand.x)
	assert_float(b.size.y).is_greater_equal(zeilen.size() * schrift.get_height(groesse) + rand.y - 1.0)


func _layout() -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().process_frame


func _sheet() -> Control:
	return _o.get_node("Sheet")


func _label(n: String) -> Label:
	for k: Node in _sheet().find_children(n, "Label", true, false):
		if (k as Label).is_visible_in_tree():
			return k as Label
	return null


func _knopf(n: String) -> Button:
	for k: Node in _sheet().find_children(n, "Button", true, false):
		if (k as Button).is_visible_in_tree() and not k.is_queued_for_deletion():
			return k as Button
	return null


func _knoepfe() -> Array[String]:
	var liste: Array[String] = []
	for k: Node in _sheet().find_children("*", "Button", true, false):
		if (k as Button).is_visible_in_tree() and k.name != &"Zurueck":
			liste.append(String(k.name))
	return liste


func _kopftext() -> String:
	var t: String = ""
	for k: Node in _sheet().find_children("Zeile*", "Label", true, false):
		t += (k as Label).text
	return t
