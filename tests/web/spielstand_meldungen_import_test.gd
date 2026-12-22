## Beleg der Meldungen zu Import und Sperre (Spielstand-Story 039, GDD AC-40 Teil 2, AC-32 Anzeige). Erreichbar im
## Preset `Testbau` über `?szene=spielstand_meldungen_import&meldung=<Kennung>`; Kennungen: `bitte_aktualisieren`,
## `datei_beschaedigt`, `schon_geladen`, `woanders_geoeffnet`, `eintraege_fehlen`, `vergleich`,
## `vergleich_gleich` (gleiche Sicherungszeit, kein „älter“) und `vergleich_unbekannt` (Sicherungszeit 0).
## Ohne `meldung` gilt `vergleich`.
##
## Import-Sheet, Sperre und Sheet zeichnet das Presentation-Epic; diese Szene zeichnet Platzhalter nach UX-Spec
## `spielstand.md` (SL3 A, SZ1 A), der Beleg gilt der [SpielstandLesesicht]. Der Spielstand läuft gegen den
## [FakeAdapter] (auch im Web-Build, kein IndexedDB-Beleg). Die Prüfergebnisse sind bis auf `datei_beschaedigt` (echte
## [ImportPruefung] über ungültige Bytes) nachgebaute [ImportPruefung]-Werte, weil die Szene keinen Block erzeugt. Sicherungszeiten erscheinen in UTC (offen für das Presentation-Epic).
## Texte und Maße kommen aus `spielstand_meldungen.json`; die Szene schreibt nie und löst keinen Download aus.
##
## Konsolenzeilen (Vorsatz `SPIELSTAND_IMPORT:`): `MELDUNG <Kennung>`, `IMPORT_SHEET offen`, `GRUND <Kennung> <Text>`,
## `VERGLEICH <stand> spielzeit=<Text> sicherung=<Text|unbekannt> aelter=<ja|nein>`, `EINTRAG zuerst_exportieren steht`,
## `STREIFEN steht ersetzen_erlaubt=<ja|nein>`, `SPERRE steht <Kennung>` oder `SPERRE fehlt`, `BAND fehlt`,
## `SHEET steht eintraege_fehlen` oder `SHEET fehlt`, nach Eingaben `AKTION <Name>`, `VERSTANDEN`, `ABGEBROCHEN`,
## `ERSETZEN (nur Platzhalter)`, am Ende `ENDE BESTANDEN` oder `ENDE FEHLER <Grund>`.
extends Control

const MELDUNGEN_PFAD: String = "res://assets/data/darstellung/spielstand_meldungen.json"
const MELDUNGEN: Array[StringName] = [&"bitte_aktualisieren", &"datei_beschaedigt", &"schon_geladen",
		&"woanders_geoeffnet", &"eintraege_fehlen", &"vergleich", &"vergleich_gleich", &"vergleich_unbekannt"]
const GRUENDUNG_S: int = 1_790_000_000
## Beispielwerte des Vergleichs: lokal 3 Tage 4 h, Import 1 Tag 2 h (Sekunden).
const LOKAL_SPIELZEIT_S: int = 3 * 86400 + 4 * 3600
const IMPORT_SPIELZEIT_S: int = 86400 + 2 * 3600
const LOKAL_SICHERUNG: int = 1797415200
const IMPORT_SICHERUNG: int = 1797328800
const VOR: String = "SPIELSTAND_IMPORT: "

var _w: SpielstandMeldungenWerte = null
var _sicht: SpielstandLesesicht = null
var _meldung: StringName = &"vergleich"
var _pruefung: ImportPruefung = null
var _lade_ergebnis: LadeErgebnis = LadeErgebnis.new()
var _wurzel: Control = null
var _sheet: Control = null


func _ready() -> void:
	_w = SpielstandMeldungenWerte.aus_text(FileAccess.get_file_as_string(MELDUNGEN_PFAD))
	if _w == null:
		push_error("Ungültige oder fehlende Datei: %s" % MELDUNGEN_PFAD)
		print(VOR + "ENDE FEHLER Werte-Datei ungültig")
		return
	var suche: String = ""
	if OS.has_feature("web"):
		suche = str(JavaScriptBridge.eval("location.search", true))
	else:
		suche = "?" + "&".join(OS.get_cmdline_user_args())
	for teil: String in suche.trim_prefix("?").split("&", false):
		if teil.begins_with("meldung="):
			_meldung = StringName(teil.trim_prefix("meldung="))
	if not MELDUNGEN.has(_meldung):
		print(VOR + "ENDE FEHLER Unbekannte Meldung %s" % _meldung)
		return
	_zustand_herstellen()
	_aufbauen()
	print(VOR + "MELDUNG %s" % _meldung)
	var fehler: PackedStringArray = _zeigen()
	if fehler.is_empty():
		print(VOR + "ENDE BESTANDEN")
	else:
		print(VOR + "ENDE FEHLER %s" % "; ".join(fehler))


func _zustand_herstellen() -> void:
	var adapter: FakeAdapter = FakeAdapter.new()
	var spielstand: Spielstand = Spielstand.new()
	var kern: KernStatus = KernStatus.new()
	var pipeline: LadePipeline = spielstand.lade_pipeline_bauen(adapter, RegeldatenPruefer.new())
	pipeline.starten()
	spielstand.laden_auswerten(pipeline.ergebnis())
	if _meldung == &"woanders_geoeffnet":
		var e: LadePipeline.Ergebnis = LadePipeline.Ergebnis.new()
		e.status = LadePipeline.Status.BEANSPRUCHEN_GESCHEITERT
		e.adapter_ergebnis = &"woanders_geoeffnet"
		spielstand.laden_auswerten(e)
	if _meldung == &"eintraege_fehlen":
		# Der echte Weg: gewählter Platz mit der Generation der Marke `ersetzen_offen` ergibt L1 mit dem Kennzeichen.
		var gelesen: LadePipeline.Ergebnis = LadePipeline.Ergebnis.new()
		gelesen.status = LadePipeline.Status.GEWAEHLT
		gelesen.platz = LadePipeline.GelesenerPlatz.new()
		gelesen.platz.generation = 7
		gelesen.marke_generation = 7
		_lade_ergebnis = spielstand.lade_ergebnis_bauen(gelesen)
	_pruefung = _pruefung_bauen()
	_sicht = SpielstandLesesicht.new(SpeicherUmgebung.new(adapter, spielstand.auftraege()), spielstand, kern)


func _pruefung_bauen() -> ImportPruefung:
	match _meldung:
		&"datei_beschaedigt":
			var kaputt: PackedByteArray = PackedByteArray([1, 2, 3, 4])
			var leer: Array[AbschnittMigration.Fachabschnitt] = []
			return ImportPruefung.pruefen(kaputt, SpielstandExport.new(), leer, {})
		&"bitte_aktualisieren":
			return _pruefung_mit(ImportPruefung.Grund.BITTE_AKTUALISIEREN, false, 0, 0)
		&"schon_geladen":
			return _pruefung_mit(ImportPruefung.Grund.SCHON_GELADEN, true, LOKAL_SICHERUNG, LOKAL_SICHERUNG)
		&"vergleich":
			return _pruefung_mit(ImportPruefung.Grund.OK, true, IMPORT_SICHERUNG, LOKAL_SICHERUNG)
		&"vergleich_gleich":
			return _pruefung_mit(ImportPruefung.Grund.OK, true, LOKAL_SICHERUNG, LOKAL_SICHERUNG)
		&"vergleich_unbekannt":
			return _pruefung_mit(ImportPruefung.Grund.OK, true, 0, LOKAL_SICHERUNG)
	return null


func _pruefung_mit(grund: ImportPruefung.Grund, lokal: bool, import_zeit: int, lokal_zeit: int) -> ImportPruefung:
	var p: ImportPruefung = ImportPruefung.new()
	p.grund = grund
	p.lokal_vorhanden = lokal
	p.import_gruendungszeit = GRUENDUNG_S
	p.lokal_gruendungszeit = GRUENDUNG_S
	p.import_spielzeit = GRUENDUNG_S + IMPORT_SPIELZEIT_S
	p.lokal_spielzeit = GRUENDUNG_S + LOKAL_SPIELZEIT_S
	p.import_sicherungszeit = import_zeit
	p.lokal_sicherungszeit = lokal_zeit
	p.import_aelter = lokal and import_zeit < lokal_zeit
	p.lokal_aelter = lokal and lokal_zeit < import_zeit
	return p


func _aufbauen() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_wurzel = Control.new()
	_wurzel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_wurzel)
	var karte: ColorRect = ColorRect.new()
	karte.color = _w.hintergrund
	karte.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	karte.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_wurzel.add_child(karte)
	var kopf: Label = _label("Karte (Platzhalter)", _w.text_groesse)
	kopf.position = Vector2(_w.rand, 60)
	_wurzel.add_child(kopf)


func _zeigen() -> PackedStringArray:
	var fehler: PackedStringArray = []
	var sperre: StringName = _sicht.sperre()
	var erwartet_sperre: StringName = SpielstandLesesicht.SPERRE_WOANDERS_GEOEFFNET if _meldung == &"woanders_geoeffnet" \
			else SpielstandLesesicht.SPERRE_KEINE
	if sperre != erwartet_sperre:
		fehler.append("Sperre %s statt %s" % [sperre, erwartet_sperre])
	if sperre != SpielstandLesesicht.SPERRE_KEINE:
		_sperre_zeichnen(sperre)
		print(VOR + "SPERRE steht %s" % sperre)
		print(VOR + "BAND %s" % ("fehlt" if _sicht.band() == SpielstandLesesicht.BAND_KEINS else "steht"))
		if _sicht.band() != SpielstandLesesicht.BAND_KEINS:
			fehler.append("Band unter der Sperre")
	else:
		print(VOR + "SPERRE fehlt")
	var fehlen_sheet: bool = _sicht.sheet_eintraege_fehlen(_lade_ergebnis)
	if fehlen_sheet != (_meldung == &"eintraege_fehlen"):
		fehler.append("Sheet Einträge fehlen: %s" % fehlen_sheet)
	if fehlen_sheet:
		_eintraege_fehlen_zeichnen()
		print(VOR + "SHEET steht eintraege_fehlen")
	else:
		print(VOR + "SHEET fehlt")
	if _pruefung != null:
		fehler.append_array(_import_zeichnen())
	return fehler


func _import_zeichnen() -> PackedStringArray:
	var fehler: PackedStringArray = []
	_sheet = _sheet_huelle()
	var spalte: VBoxContainer = VBoxContainer.new()
	spalte.add_theme_constant_override(&"separation", 8)
	_sheet.add_child(spalte)
	print(VOR + "IMPORT_SHEET offen")
	spalte.add_child(_label(_w.vergleich_text(&"import_titel"), _w.titel_groesse))
	var meldung: StringName = _sicht.import_meldung(_pruefung)
	var erwartet_meldung: StringName = &""
	match _meldung:
		&"bitte_aktualisieren", &"datei_beschaedigt", &"schon_geladen":
			erwartet_meldung = _meldung
	if meldung != erwartet_meldung:
		fehler.append("Grund %s statt %s" % [meldung, erwartet_meldung])
	if meldung != &"":
		var text: String = _w.grund_text(meldung)
		if text == "":
			fehler.append("Grund-Text fehlt")
		spalte.add_child(_umbruch(text))
		print(VOR + "GRUND %s %s" % [meldung, text])
		if not _sicht.import_sheet_bleibt_offen(_pruefung):
			fehler.append("Import-Sheet schließt")
	else:
		spalte.add_child(_umbruch(_w.vergleich_text(&"import_hinweis")))
	if _sicht.vergleich_zeigen(_pruefung):
		for zeile: SpielstandLesesicht.VergleichsZeile in _sicht.vergleichszeilen(_pruefung):
			var sicherung: String = _w.vergleich_text(&"unbekannt")
			if zeile.sicherung_bekannt():
				sicherung = Time.get_datetime_string_from_unix_time(zeile.sicherungszeit, true).substr(0, 16)
			var trenner: String = _w.vergleich_text(&"trenner")
			var text: String = trenner.join([_w.vergleich_text(zeile.stand), _w.spielzeit_text(zeile.spielzeit_s),
					sicherung])
			if zeile.aelter:
				text += trenner + _w.vergleich_text(&"aelter")
			spalte.add_child(_umbruch(text))
			print(VOR + "VERGLEICH %s spielzeit=%s sicherung=%s aelter=%s" % [zeile.stand,
					_w.spielzeit_text(zeile.spielzeit_s), sicherung, "ja" if zeile.aelter else "nein"])
		_vergleich_pruefen(fehler)
		var export: Button = _knopf(_w.vergleich_text(&"zuerst_exportieren") + _w.vergleich_text(&"pfeil"))
		export.pressed.connect(func() -> void: print(VOR + "AKTION zuerst_exportieren"))
		spalte.add_child(export)
		print(VOR + "EINTRAG zuerst_exportieren steht")
		spalte.add_child(_label(_w.vergleich_text(&"streifen_frage"), _w.titel_groesse))
		spalte.add_child(_umbruch(_w.vergleich_text(&"streifen_folge")))
		spalte.add_child(_umbruch(_w.vergleich_text(&"streifen_unumkehrbar")))
		var reihe: HBoxContainer = HBoxContainer.new()
		var abbrechen: Button = _knopf(_w.vergleich_text(&"abbrechen"))
		abbrechen.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		abbrechen.pressed.connect(func() -> void: print(VOR + "ABGEBROCHEN"))
		var ersetzen: Button = _knopf(_w.vergleich_text(&"ersetzen"))
		ersetzen.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		ersetzen.pressed.connect(func() -> void: print(VOR + "ERSETZEN (nur Platzhalter)"))
		reihe.add_child(abbrechen)
		reihe.add_child(ersetzen)
		spalte.add_child(reihe)
		print(VOR + "STREIFEN steht ersetzen_erlaubt=%s" % ("ja" if _sicht.ersetzen_erlaubt(_pruefung) else "nein"))
	else:
		for kennung: StringName in [&"import_datei", &"import_text"]:
			spalte.add_child(_knopf(_w.vergleich_text(kennung)))
		if _meldung.begins_with("vergleich"):
			fehler.append("Vergleich fehlt")
	return fehler


## Prüft die Erwartung je Vergleichsvariante: normal einer älter (Import), gleich keiner, unbekannt Import unbekannt.
func _vergleich_pruefen(fehler: PackedStringArray) -> void:
	var zeilen: Array[SpielstandLesesicht.VergleichsZeile] = _sicht.vergleichszeilen(_pruefung)
	if zeilen.size() != 2:
		fehler.append("Vergleich hat %d Zeilen" % zeilen.size())
		return
	match _meldung:
		&"vergleich":
			if zeilen[0].aelter or not zeilen[1].aelter:
				fehler.append("Import müsste älter sein")
		&"vergleich_gleich":
			if zeilen[0].aelter or zeilen[1].aelter:
				fehler.append("Kein Stand dürfte älter sein")
		&"vergleich_unbekannt":
			if zeilen[1].sicherung_bekannt():
				fehler.append("Sicherungszeit müsste unbekannt sein")


func _sperre_zeichnen(sperre: StringName) -> void:
	var feld: ColorRect = ColorRect.new()
	feld.color = _w.scrim
	feld.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_wurzel.add_child(feld)
	var spalte: VBoxContainer = VBoxContainer.new()
	spalte.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	spalte.offset_left = _w.rand
	spalte.offset_right = -_w.rand
	spalte.offset_bottom = -_w.rand
	spalte.alignment = BoxContainer.ALIGNMENT_END
	spalte.add_theme_constant_override(&"separation", 12)
	feld.add_child(spalte)
	spalte.add_child(_label(_w.sperre_titel(sperre), _w.titel_groesse))
	spalte.add_child(_umbruch(_w.sperre_text(sperre)))
	for aktion: StringName in _sicht.sperre_aktionen():
		var k: Button = _knopf(_w.aktion_text(aktion))
		k.pressed.connect(func() -> void: print(VOR + "AKTION %s" % aktion))
		spalte.add_child(k)


func _eintraege_fehlen_zeichnen() -> void:
	_sheet = _sheet_huelle()
	var spalte: VBoxContainer = VBoxContainer.new()
	spalte.add_theme_constant_override(&"separation", 12)
	_sheet.add_child(spalte)
	spalte.add_child(_label(_w.eintraege_fehlen_titel, _w.titel_groesse))
	spalte.add_child(_umbruch(_w.eintraege_fehlen_text))
	var k: Button = _knopf(_w.eintraege_fehlen_knopf)
	k.pressed.connect(func() -> void:
		_sheet.queue_free()
		print(VOR + "VERSTANDEN"))
	spalte.add_child(k)


func _sheet_huelle() -> PanelContainer:
	var h: PanelContainer = PanelContainer.new()
	h.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	h.grow_vertical = Control.GROW_DIRECTION_BEGIN
	var s: StyleBoxFlat = StyleBoxFlat.new()
	s.bg_color = _w.grund
	s.border_color = _w.kante
	s.set_border_width_all(1)
	s.set_corner_radius_all(_w.radius)
	s.set_content_margin_all(_w.rand)
	h.add_theme_stylebox_override(&"panel", s)
	_wurzel.add_child(h)
	return h


func _knopf(text: String) -> Button:
	var k: Button = Button.new()
	k.text = text
	k.custom_minimum_size = Vector2(0, _w.knopf_hoehe)
	k.add_theme_font_size_override(&"font_size", _w.text_groesse)
	return k


func _umbruch(text: String) -> Label:
	var l: Label = _label(text, _w.text_groesse)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l


func _label(text: String, groesse: int) -> Label:
	var l: Label = Label.new()
	l.text = text
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.add_theme_font_size_override(&"font_size", groesse)
	l.add_theme_color_override(&"font_color", _w.schrift)
	return l
