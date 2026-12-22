## EO Story 032, eingehängt: Exportieren, Importieren, „Text einfügen“, Vergleich mit „Ersetzen“ und Streifen „Neue Welt“ in der
## echten Szene `oberflaeche.tscn` (UX-Spec `spielstand.md`). Der Host ist der Test: Er ruft die `spielstand_*`-Methoden und
## hört auf die Signale. Tipps laufen über die echten Knöpfe.
extends GdUnitTestSuite

const SZENE: String = "res://src/anzeige/oberflaeche/oberflaeche.tscn"
const MELDUNGEN: String = "res://assets/data/darstellung/spielstand_meldungen.json"
const NETZ_HOLT_AUF: String = "Netz holt auf"
const TASTATUR_H: float = 300.0
const SAFE_U: float = 34.0
const DATEINAME: String = "otd-2026-12-22.otd"
const SIGNALE: Array[StringName] = [&"spielstand_export_datei_getippt", &"spielstand_export_text_getippt",
		&"spielstand_import_datei_getippt", &"spielstand_ersetzen_bestaetigt", &"spielstand_ersetzen_abgebrochen",
		&"spielstand_neue_welt_bestaetigt", &"spielstand_neue_welt_abgebrochen", &"spielstand_zuerst_exportieren_getippt"]


class ZustandLs extends EoFakeLs:
	var zustand: StringName = KernZustand.LIVE

	func kern_status() -> KernStatus:
		var s: KernStatus = KernStatus.new()
		s.zustand = zustand
		return s


var _ls: ZustandLs
var _karte: EoFakeKarte
var _o: Oberflaeche
var _gemeldet: Array[String] = []


func before_test() -> void:
	_gemeldet = []
	_ls = ZustandLs.new()
	_karte = auto_free(EoFakeKarte.new())
	var bild: SubViewport = auto_free(SubViewport.new())
	bild.size = Vector2i(390, 844)
	add_child(bild)
	_o = load(SZENE).instantiate() as Oberflaeche
	bild.add_child(_o)
	_o.set_process(false)
	_o.einrichten(_ls, EoFakeKern.new(), EoFakePrognose.new(), _karte,
			func(k: StringName) -> String: return NETZ_HOLT_AUF if k == BrennpunkteLesesicht.SPERRE_NICHT_LIVE else String(k),
			EoFakeLs.brennpunkte_lesen, null, null, null,
			SpielstandMeldungenWerte.aus_text(FileAccess.get_file_as_string(MELDUNGEN)))
	for s: StringName in SIGNALE:
		_o.connect(s, func() -> void: _gemeldet.append(String(s)))
	_o.spielstand_import_text_geprueft.connect(func(t: String) -> void: _gemeldet.append("text:" + t))


# Export: Stand, Dateiname, beide Wege; das Ergebnis des Hosts steht als Unterzeile mit Kerbe
func test_export_zeigt_stand_und_meldet_beide_wege() -> void:
	_o.spielstand_export_zeigen("otd-2026-12-22.otd", false, 1336, 0, 3 * 86400 + 4 * 3600)

	assert_str(_text()).contains("otd-2026-12-22.otd").contains("unbekannt").contains("3 Tage 4 h").contains("1 336 Zeichen")
	_knopf("Datei").pressed.emit()
	_knopf("Text").pressed.emit()
	assert_array(_gemeldet).contains_exactly(["spielstand_export_datei_getippt", "spielstand_export_text_getippt"])
	assert_bool(_knopf("Datei").has_node("Kerbe")).is_false()

	_o.spielstand_export_melden(&"datei")
	assert_str(_knopf("Datei").text).contains("Gesichert als Datei")
	assert_bool(_knopf("Datei").has_node("Kerbe")).is_true()
	_o.spielstand_export_melden(&"text")
	assert_str(_knopf("Text").text).contains("Kopiert · 1 336 Zeichen")
	_o.spielstand_export_melden(&"gescheitert")
	assert_str(_text()).contains("nicht geklappt")
	assert_bool(_knopf("Text").disabled).is_false()


# Rohexport: nur ein Eintrag, der Grund steht im Kopf
func test_rohexport_hat_nur_einen_eintrag() -> void:
	_o.spielstand_export_zeigen("otd-roh-2026-12-22.otd", true, 0, 0, 0)

	assert_str(_knopf("Datei").text).contains("Rohexport")
	assert_object(_knopf("Text")).is_null()
	assert_str(_text()).contains("Kein gültiger Stand gefunden")


# Import: Einträge bleiben bei einem Grund stehen; ein zweiter Ruf stapelt nicht
func test_import_zeigt_grund_und_behaelt_eintraege() -> void:
	_o.spielstand_import_zeigen()
	_o.spielstand_import_zeigen(&"datei_beschaedigt")

	assert_int(_o.stapel().tiefe()).is_equal(1)
	assert_str(_text()).contains("beschädigt")
	_knopf("Datei").pressed.emit()
	assert_array(_gemeldet).contains_exactly(["spielstand_import_datei_getippt"])


# „Text einfügen“: ohne Text gesperrt, danach meldet „Prüfen“ einmal und das Sheet wartet auf den Host
func test_text_einfuegen_prueft_einmal_und_wartet() -> void:
	var p: FestePlattform = _plattform()
	_o.spielstand_import_zeigen()
	_knopf("Text").pressed.emit()
	assert_int(_o.stapel().tiefe()).is_equal(2)
	assert_bool(_knopf("Ausfuehren").disabled).is_true()

	(_inhalt() as EoSpielstandSheetKnoten).feld_tippen()
	assert_that(p.aufrufe()[0][&"art"]).is_equal(&"import_text")
	p.eingabe_einspeisen("LWEX123")
	assert_str(_text()).contains("7 Zeichen")
	assert_bool(_knopf("Ausfuehren").disabled).is_false()
	_knopf("Ausfuehren").pressed.emit()

	assert_array(_gemeldet).contains_exactly(["text:LWEX123"])
	assert_that(p.aufrufe().back()[&"name"]).is_equal(FestePlattform.SCHLIESSEN)
	assert_bool(_knopf("Ausfuehren").disabled).is_true()
	assert_str(_knopf("Ausfuehren").text).is_equal("Wird geprüft …")
	_o.systemgeste_zurueck()
	assert_int(_o.stapel().tiefe()).is_equal(2)

	_o.spielstand_import_zeigen(&"schon_geladen")
	assert_int(_o.stapel().tiefe()).is_equal(1)
	assert_str(_text()).contains("Schon geladen")


# Die Tastatur hebt nur „Text einfügen“ an; danach steht das Sheet wieder unten
func test_tastatur_hebt_nur_text_einfuegen() -> void:
	var p: FestePlattform = _plattform()
	_o.spielstand_import_zeigen()
	_knopf("Text").pressed.emit()
	p.lage_setzen(PlattformLage.new({&"tastatur_hoehe": TASTATUR_H}))
	await _layout()
	assert_float(_sheet().get_rect().end.y).is_equal_approx(844.0 - TASTATUR_H, 0.5)
	var h: float = _sheet().size.y

	_o.systemgeste_zurueck()
	await _layout()
	assert_float(_sheet().get_rect().end.y).is_equal_approx(844.0, 0.5)
	assert_float(h).is_less(844.0 - TASTATUR_H)


# Unter der Knopfzeile bleiben `rand_unten` und die Safe Area frei
func test_unterer_rand_haelt_safe_area_frei() -> void:
	_plattform().lage_setzen(PlattformLage.new({&"safe_u": 34.0}))
	_o.spielstand_vergleich_zeigen(_pruefung())
	await _layout()

	assert_float(_knopf("Ausfuehren").get_global_rect().end.y).is_less_equal(844.0 - 34.0)


# Vergleich: beide Stände, „älter“, „Ersetzen“ meldet einmal und sperrt alles, bis der Host schließt
func test_vergleich_ersetzen_meldet_einmal_und_sperrt() -> void:
	_o.spielstand_vergleich_zeigen(_pruefung())
	assert_str(_text()).contains("Diese Welt").contains("Import").contains("älter").contains("Nicht rückgängig zu machen.")
	assert_str(_knopf("Ausfuehren").text).is_equal("Ersetzen")

	_knopf("Ausfuehren").pressed.emit()
	assert_str(_knopf("Ausfuehren").text).is_equal("Wird ersetzt …")
	assert_bool(_knopf("Abbrechen").disabled).is_true()
	assert_bool(_knopf("ZuerstExportieren").disabled).is_true()
	_o.systemgeste_zurueck()
	_o.schliessen()
	_karte.treffer.emit(Oberflaeche.TREFFER_LEER, PackedInt64Array(), Vector2.ZERO)
	assert_int(_o.stapel().tiefe()).is_equal(1)

	_o.spielstand_sheet_schliessen()
	assert_bool(_o.stapel().leer()).is_true()
	assert_bool(_o.eingabe_frei()).is_true()
	assert_array(_gemeldet).contains_exactly(["spielstand_ersetzen_bestaetigt"])


# „Abbrechen“ zeigt wieder „Importieren“; auch der Weg über die Karte meldet den Abbruch genau einmal
func test_vergleich_abbruch_meldet_genau_einmal() -> void:
	_o.spielstand_vergleich_zeigen(_pruefung())
	_knopf("Abbrechen").pressed.emit()
	assert_that(_o.offene_oberflaeche()).is_equal(EoSpielstandSheets.IMPORT)
	assert_array(_gemeldet).contains_exactly(["spielstand_ersetzen_abgebrochen"])

	_gemeldet.clear()
	_o.spielstand_vergleich_zeigen(_pruefung())
	_o.schliessen()
	assert_array(_gemeldet).contains_exactly(["spielstand_ersetzen_abgebrochen"])


# „Zuerst exportieren“ legt den Export darüber; „‹ Zurück“ führt ohne Abbruch zum Vergleich
func test_zuerst_exportieren_fuehrt_zurueck_zum_vergleich() -> void:
	_o.spielstand_import_zeigen()
	_o.spielstand_vergleich_zeigen(_pruefung())
	_knopf("ZuerstExportieren").pressed.emit()
	_o.spielstand_export_zeigen("otd-2026-12-22.otd", false, 10, 0, 0)
	assert_that(_o.offene_oberflaeche()).is_equal(EoSpielstandSheets.EXPORT)
	_knopf("Zurueck").pressed.emit()

	assert_that(_o.offene_oberflaeche()).is_equal(EoSpielstandSheets.VERGLEICH)
	assert_array(_gemeldet).contains_exactly(["spielstand_zuerst_exportieren_getippt"])


# SZ2 A: außerhalb von Live steht „Netz holt auf“, „Ersetzen“ bleibt frei
func test_vergleich_ausserhalb_live_bleibt_frei() -> void:
	_o.spielstand_vergleich_zeigen(_pruefung())
	assert_bool((_inhalt().find_child("Netz", true, false) as Label).visible).is_false()
	_ls.zustand = KernZustand.LADEN
	_o._process(0.0)

	var netz: Label = _inhalt().find_child("Netz", true, false)
	assert_bool(netz.visible).is_true()
	assert_str(netz.text).is_equal(NETZ_HOLT_AUF)
	assert_bool(_knopf("Ausfuehren").disabled).is_false()


# Neue Welt: einzige Ebene; „Abbrechen“ schließt und meldet, „Neue Welt“ wartet auf den Host
func test_neue_welt_streifen() -> void:
	_o.spielstand_import_zeigen()
	_o.spielstand_neue_welt_streifen_zeigen("Nordlicht", "Petrol", "Hamburg")
	assert_int(_o.stapel().tiefe()).is_equal(1)
	assert_str(_text()).contains("Nordlicht · Petrol · Hamburg")
	_knopf("Abbrechen").pressed.emit()
	assert_bool(_o.stapel().leer()).is_true()

	_o.spielstand_neue_welt_streifen_zeigen("Nordlicht", "Petrol", "Hamburg")
	_knopf("Ausfuehren").pressed.emit()
	assert_str(_knopf("Ausfuehren").text).is_equal("Wird angelegt …")
	_o.neuer_besuch()
	assert_array(_gemeldet).contains_exactly(["spielstand_neue_welt_abgebrochen", "spielstand_neue_welt_bestaetigt"])


# ADR-0009 §13: Über „Datei“ und „Text“ im Export liegt je eine Tippfläche mit Dateiname bzw. Beschriftung und dem Inhalt des Hosts
func test_export_legt_tippflaechen_ueber_beide_eintraege() -> void:
	var p: FestePlattform = _plattform_mit_inhalt()
	_o.spielstand_export_zeigen(DATEINAME, false, 10, 0, 0)
	await _layout()

	assert_array(p.tippflaechen().keys()).contains_exactly_in_any_order(
			[PlattformPort.TIPPFLAECHE_EXPORT_DATEI, PlattformPort.TIPPFLAECHE_EXPORT_TEXT])
	_flaeche_pruefen(p, PlattformPort.TIPPFLAECHE_EXPORT_DATEI, PlattformPort.TIPP_DATEI_SICHERN, "Datei", DATEINAME)
	_flaeche_pruefen(p, PlattformPort.TIPPFLAECHE_EXPORT_TEXT, PlattformPort.TIPP_TEXT_KOPIEREN, "Text", "Als Text kopieren")
	assert_that(p.tippflaechen()[PlattformPort.TIPPFLAECHE_EXPORT_DATEI][&"inhalt"]).is_equal(
			_inhalt_des_hosts(PlattformPort.TIPPFLAECHE_EXPORT_DATEI))
	assert_that(p.tippflaechen()[PlattformPort.TIPPFLAECHE_EXPORT_TEXT][&"inhalt"]).is_equal(
			_inhalt_des_hosts(PlattformPort.TIPPFLAECHE_EXPORT_TEXT))


# Rohexport und Import haben nur die Fläche über „Datei“; „Text einfügen“ bleibt ein Knopf
func test_rohexport_und_import_legen_nur_die_datei_flaeche() -> void:
	var p: FestePlattform = _plattform_mit_inhalt()
	_o.spielstand_export_zeigen(DATEINAME, true, 0, 0, 0)
	await _layout()
	assert_array(p.tippflaechen().keys()).contains_exactly([PlattformPort.TIPPFLAECHE_EXPORT_DATEI])

	_o.schliessen()
	_o.spielstand_import_zeigen()
	await _layout()
	assert_array(p.tippflaechen().keys()).contains_exactly([PlattformPort.TIPPFLAECHE_IMPORT_DATEI])
	_flaeche_pruefen(p, PlattformPort.TIPPFLAECHE_IMPORT_DATEI, PlattformPort.TIPP_DATEI_WAEHLEN, "Datei", "Datei wählen")


# Rückt das Sheet, folgt die Fläche; das Ergebnis des Hosts baut den Inhalt neu, und beide Flächen liegen wieder richtig
func test_tippflaeche_folgt_dem_eintrag() -> void:
	var p: FestePlattform = _plattform_mit_inhalt()
	_o.spielstand_export_zeigen(DATEINAME, false, 10, 0, 0)
	await _layout()
	var vorher: Rect2 = p.tippflaechen()[PlattformPort.TIPPFLAECHE_EXPORT_DATEI][&"rechteck"]
	p.lage_setzen(PlattformLage.new({&"safe_u": SAFE_U}))
	_o._process(0.0)
	await _layout()
	assert_that(p.tippflaechen()[PlattformPort.TIPPFLAECHE_EXPORT_DATEI][&"rechteck"]).is_not_equal(vorher)
	_flaeche_pruefen(p, PlattformPort.TIPPFLAECHE_EXPORT_DATEI, PlattformPort.TIPP_DATEI_SICHERN, "Datei", DATEINAME)

	_o.spielstand_export_melden(EoSpielstandSheets.ERGEBNIS_GESCHEITERT)
	await _layout()
	assert_int(p.tippflaechen().size()).is_equal(2)
	_flaeche_pruefen(p, PlattformPort.TIPPFLAECHE_EXPORT_DATEI, PlattformPort.TIPP_DATEI_SICHERN, "Datei", DATEINAME)


# Schließen, ein Sheet darüber und eine Sperre der ganzen Oberfläche nehmen die Flächen weg; danach liegen sie wieder
func test_tippflaechen_gehen_mit_sheet_und_sperre() -> void:
	var p: FestePlattform = _plattform_mit_inhalt()
	_o.spielstand_import_zeigen()
	await _layout()
	_knopf("Text").pressed.emit()
	assert_dict(p.tippflaechen()).is_empty()
	_o.systemgeste_zurueck()
	await _layout()
	assert_int(p.tippflaechen().size()).is_equal(1)

	_o.querformat_setzen(true)
	await _layout()
	assert_dict(p.tippflaechen()).is_empty()
	_o.querformat_setzen(false)
	await _layout()
	assert_int(p.tippflaechen().size()).is_equal(1)

	_o.schliessen()
	assert_dict(p.tippflaechen()).is_empty()


# Der Druckzustand der Fläche färbt den Eintrag wie ein gedrückter Knopf; geht die Fläche, endet er ohne „false“
func test_druck_der_flaeche_faerbt_den_eintrag() -> void:
	var p: FestePlattform = _plattform_mit_inhalt()
	_o.spielstand_export_zeigen(DATEINAME, false, 10, 0, 0)
	await _layout()
	p.druck_einspeisen(PlattformPort.TIPPFLAECHE_EXPORT_DATEI, true)
	assert_object(_knopf("Datei").get_theme_stylebox(&"normal")).is_same(_knopf("Datei").get_theme_stylebox(&"pressed"))
	assert_object(_knopf("Text").get_theme_stylebox(&"normal")).is_not_same(_knopf("Text").get_theme_stylebox(&"pressed"))
	p.druck_einspeisen(PlattformPort.TIPPFLAECHE_EXPORT_DATEI, false)
	assert_bool(_knopf("Datei").has_theme_stylebox_override(&"normal")).is_false()

	p.druck_einspeisen(PlattformPort.TIPPFLAECHE_EXPORT_DATEI, true)
	_o.querformat_setzen(true)
	await _layout()
	assert_bool(_knopf("Datei").has_theme_stylebox_override(&"normal")).is_false()


# Ohne Host-Inhalt oder wenn der Port keine Fläche legen kann, bleibt der Knopf der Weg
func test_ohne_inhalt_oder_flaeche_bleibt_der_knopf() -> void:
	var p: FestePlattform = _plattform()
	_o.spielstand_export_zeigen(DATEINAME, false, 10, 0, 0)
	await _layout()
	assert_dict(p.tippflaechen()).is_empty()

	_o.schliessen()
	_o.spielstand_inhalt = _inhalt_des_hosts
	p.tippflaechen_erlauben(false)
	_o.spielstand_export_zeigen(DATEINAME, false, 10, 0, 0)
	await _layout()
	assert_dict(p.tippflaechen()).is_empty()
	_knopf("Datei").pressed.emit()
	assert_array(_gemeldet).contains_exactly(["spielstand_export_datei_getippt"])


func _inhalt_des_hosts(kennung: int) -> PackedByteArray:
	return PackedByteArray([kennung, 7])


func _plattform_mit_inhalt() -> FestePlattform:
	_o.spielstand_inhalt = _inhalt_des_hosts
	return _plattform()


func _flaeche_pruefen(p: FestePlattform, kennung: int, art: StringName, knoten: String, beschriftung: String) -> void:
	var f: Dictionary = p.tippflaechen()[kennung]
	assert_that(f[&"art"]).is_equal(art)
	assert_str(f[&"beschriftung"]).is_equal(beschriftung)
	assert_that(f[&"rechteck"]).is_equal(_knopf(knoten).get_global_rect())
	assert_bool((f[&"rechteck"] as Rect2).has_area()).is_true()


# Spielstand Regel 4: Der Vergleich nennt das Alter der Welt, ohne Gründungszeit „unbekannt“, nie die Tage seit 1970.
func test_vergleich_nennt_das_alter_der_welt_oder_unbekannt() -> void:
	_o.spielstand_vergleich_zeigen(_pruefung())
	assert_str(_text()).contains("Spielzeit 9 Tage 0 h").contains("Spielzeit unbekannt").not_contains("20790")


func test_export_ohne_gruendungszeit_nennt_unbekannt() -> void:
	_o.spielstand_export_zeigen(DATEINAME, false, 10, 1_797_000_000, -1)
	assert_str(_text()).contains("Spielzeit unbekannt")


func _pruefung() -> ImportPruefung:
	var p: ImportPruefung = ImportPruefung.new()
	p.grund = ImportPruefung.Grund.OK
	p.lokal_vorhanden = true
	p.lokal_spielzeit = 20_800 * 86400
	p.lokal_gruendungszeit = 20_791 * 86400
	p.lokal_sicherungszeit = 1_797_000_000
	p.import_spielzeit = 20_790 * 86400
	p.import_gruendungszeit = 0
	p.import_sicherungszeit = 1_796_000_000
	p.import_aelter = true
	return p


func _plattform() -> FestePlattform:
	var p: FestePlattform = auto_free(FestePlattform.new())
	_o.plattform_verbinden(p, func(k: StringName) -> String: return String(k))
	return p


func _sheet() -> Control:
	return _o.get_node(^"Sheet")


func _inhalt() -> Node:
	for k: Node in _sheet().get_children():
		if k is EoSpielstandSheetKnoten:
			return k
	return null


func _knopf(knoten: String) -> Button:
	return _inhalt().find_child(knoten, true, false) as Button


func _text() -> String:
	var teile: PackedStringArray = []
	for k: Node in _inhalt().find_children("*", "", true, false):
		if k is Label or k is Button:
			teile.append(k.get(&"text"))
	return "\n".join(teile)


func _layout() -> void:
	await get_tree().process_frame
	await get_tree().process_frame
