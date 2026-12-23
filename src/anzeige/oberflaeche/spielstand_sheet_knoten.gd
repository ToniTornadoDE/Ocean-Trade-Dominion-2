## Zeichnet ein Spielstand-Sheet aus seinem [EoSpielstandSheets.Stand] (EO Story 032; UX-Spec `spielstand.md`, SL1 A bis SL3 A,
## SZ1 A) und reicht Tipps an [EoSpielstandSheets] weiter.
##
## „Text einfügen“ nutzt die Bildschirmtastatur über den [PlattformPort] wie das Gründungsblatt (ADR-0009 §9): Ein
## `<textarea>` liegt über dem Feld der Szene, solange es offen ist. Ohne Port (Desktop) nimmt das Feld der Szene die Eingabe.
##
## Über „Datei“ und „Text“ im Export und „Datei“ im Import liegt je eine Tippfläche des Ports (ADR-0009 §13,
## [method tippflaechen_einrichten]). Ihr Ergebnis wertet der Host aus; ohne Fläche wirkt der Knopf darunter.
##
## „Messung teilen“ (Test-Messung Story 011) hat dieselbe Form wie der Export, mit Vorschau des Texts.
##
## Knotennamen: `Kopf` mit `Zurueck` und `Titel`; `Zeile0` … (Lesezeilen); Einträge `Datei`, `Text`, `ZuerstExportieren`; `Feld`,
## `Zeichen`; `Vorschau`; `Knoepfe` mit `Abbrechen` und `Ausfuehren`.
class_name EoSpielstandSheetKnoten
extends VBoxContainer

## Feldart des mehrzeiligen HTML-Felds ([method PlattformPort.texteingabe_oeffnen]).
const FELDART: StringName = &"import_text"


## V-förmige Kerbe an einem Eintrag nach einem gelungenen Export (UX KO2, Muster B4).
class Kerbe extends Control:
	var farbe: Color = Color.WHITE
	var dicke: float = 1.0

	func _draw() -> void:
		draw_polyline(PackedVector2Array([Vector2.ZERO, Vector2(size.x / 2.0, size.y), Vector2(size.x, 0.0)]), farbe, dicke, true)


# Eine Tippfläche über einem Eintrag.
class Flaeche extends RefCounted:
	var kennung: int = 0
	var art: StringName = &""
	var knopf: Button = null
	var beschriftung: String = ""
	# Beim Port gemeldet; bleibt nach einem Fehlschlag gesetzt, damit nicht jedes Bild ein neuer Versuch folgt.
	var gemeldet: bool = false
	var rechteck: Rect2 = Rect2()


var _ablauf: EoSpielstandSheets
var _stand: EoSpielstandSheets.Stand
var _meldungen: SpielstandMeldungenWerte
var _werte: SpielstandSheetsWerte
var _masse: OberflaecheMasse
var _plattform: PlattformPort
var _zeitzone_min: int = 0
var _live: Callable
var _netz_text: String = ""
var _zurueck: Callable = Callable()

var _messung: MessungTeilenWerte = null
var _zeilen: int = 0
var _rand: Control = null
var _netz_zeile: Label = null
var _feld: TextEdit = null
var _zeichen: Label = null
var _pruefen: Button = null
var _eingabe_offen: bool = false
var _offenes_rechteck: Rect2 = Rect2()
var _flaechen: Array[Flaeche] = []
var _flaechen_inhalt: Callable = Callable()
var _flaechen_frei: Callable = Callable()
# Spalte der Lesezeilen: das Blatt selbst oder sein scrollender Teil.
var _spalte: Container = self


## [param stand] ist der Zustand des Sheets, [param zurueck] der Weg eine Ebene zurück (ungültig auf Ebene 1),
## [param zeitzone_min] der Abstand der Ortszeit zu UTC in Minuten. [param live] ist `func() -> bool`; außerhalb von Live steht
## [param netz_text] im Kopf des Vergleichs (SZ2 A), der Knopf bleibt frei.
func _init(ablauf: EoSpielstandSheets, stand: EoSpielstandSheets.Stand, meldungen: SpielstandMeldungenWerte,
		werte: SpielstandSheetsWerte, masse: OberflaecheMasse, plattform: PlattformPort, zeitzone_min: int,
		zurueck: Callable, live: Callable, netz_text: String) -> void:
	_ablauf = ablauf
	_stand = stand
	_meldungen = meldungen
	_werte = werte
	_masse = masse
	_plattform = plattform
	_zeitzone_min = zeitzone_min
	_zurueck = zurueck
	_live = live
	_netz_text = netz_text


## Vor dem Einhängen: Texte und Maße von „Messung teilen“; nur dieses Sheet braucht sie.
func messung_werte_setzen(werte: MessungTeilenWerte) -> void:
	_messung = werte


## Vor dem Einhängen: [param inhalt] ist `func(kennung: int) -> PackedByteArray` mit den Bytes je Tippfläche; ungültig legt
## das Sheet keine Fläche. [param frei] ist `func() -> bool`; solange es falsch liefert (Querformat, Einstieg, Lauf), liegt keine.
func tippflaechen_einrichten(inhalt: Callable, frei: Callable) -> void:
	_flaechen_inhalt = inhalt
	_flaechen_frei = frei


func _ready() -> void:
	match _stand.art:
		EoSpielstandSheets.EXPORT:
			_export_zeichnen()
		EoSpielstandSheets.IMPORT:
			_import_zeichnen()
		EoSpielstandSheets.TEXT:
			_text_zeichnen()
		EoSpielstandSheets.VERGLEICH:
			_vergleich_zeichnen()
		EoSpielstandSheets.NEUE_WELT:
			_neue_welt_zeichnen()
		EoSpielstandSheets.MESSUNG:
			_messung_zeichnen()
	_rand = Control.new()
	_rand.name = "Rand"
	add_child(_rand)
	_rand_setzen()
	if _plattform != null and _stand.art == EoSpielstandSheets.TEXT:
		_plattform.texteingabe_geaendert.connect(_auf_text)
		_plattform.texteingabe_beendet.connect(_auf_beendet)
	if _plattform != null:
		_plattform.tippflaeche_gedrueckt.connect(_auf_druck)


# Je Bild, auch ohne Kern (Rohexport nach „Laden gescheitert“): Die Flächen folgen Lage, Sichtbarkeit und Sperre.
func _process(_delta: float) -> void:
	if _plattform == null or not _flaechen_inhalt.is_valid():
		return
	var frei: bool = is_visible_in_tree() and (not _flaechen_frei.is_valid() or _flaechen_frei.call())
	for f: Flaeche in _flaechen:
		if frei:
			_flaeche_nachfuehren(f)
		else:
			_flaeche_entfernen(f)


func _exit_tree() -> void:
	if _plattform != null:
		for f: Flaeche in _flaechen:
			_flaeche_entfernen(f)
		_plattform.tippflaeche_gedrueckt.disconnect(_auf_druck)
	if _plattform == null or _stand.art != EoSpielstandSheets.TEXT:
		return
	_eingabe_schliessen()
	_plattform.texteingabe_geaendert.disconnect(_auf_text)
	_plattform.texteingabe_beendet.disconnect(_auf_beendet)


## Je Bild: Zeile „Netz holt auf“ nach dem Zustand des Kerns; das offene HTML-Feld folgt dem Feld der Szene.
func aktualisieren(_snapshot: Snapshot) -> void:
	_rand_setzen()
	if _netz_zeile != null:
		_netz_zeile.visible = _live.is_valid() and not _live.call()
	if _eingabe_offen and _feld.get_global_rect() != _offenes_rechteck:
		_eingabe_offen = false
		_eingabe_oeffnen()


## Tipp aufs Textfeld: öffnet das HTML-Feld; ohne Port bekommt das Feld der Szene den Fokus.
func feld_tippen() -> void:
	if _feld == null or _stand.wartet:
		return
	if _plattform == null:
		_feld.grab_focus()
	else:
		_eingabe_oeffnen()


# Abstand unter dem letzten Element: `rand_unten` und die Safe Area; über der Tastatur nur `rand_unten`.
func _rand_setzen() -> void:
	var unten: float = _masse.rand_unten
	if _plattform != null and _plattform.lage().tastatur_hoehe <= 0.0:
		unten += _plattform.lage().safe_u
	_rand.custom_minimum_size.y = unten


func _export_zeichnen() -> void:
	_kopf(_meldungen.eintrag_text(SpielstandLesesicht.EINTRAG_EXPORTIEREN))
	if _stand.ergebnis == EoSpielstandSheets.ERGEBNIS_GESCHEITERT:
		_zeile(_werte.text(&"export_gescheitert"))
	if _stand.roh:
		_zeile(_werte.text(&"export_roh_grund"))
	else:
		_zeile(_werte.text(&"stand").format({"zeit": _zeit(_stand.sicherungszeit),
				"dauer": _dauer(_stand.spielzeit_s)}), true)
	_zeile(_stand.dateiname, true)
	var als_datei: bool = _stand.ergebnis == EoSpielstandSheets.ERGEBNIS_DATEI
	_eintrag("Datei", _werte.text(&"export_roh" if _stand.roh else &"export_datei"),
			_werte.text(&"export_als_datei" if als_datei else &"export_datei_unterzeile"), als_datei,
			_ablauf.export_datei_getippt.emit)
	_flaeche("Datei", PlattformPort.TIPPFLAECHE_EXPORT_DATEI, PlattformPort.TIPP_DATEI_SICHERN, _stand.dateiname)
	if _stand.roh:
		return
	var kopiert: bool = _stand.ergebnis == EoSpielstandSheets.ERGEBNIS_TEXT
	_eintrag("Text", _werte.text(&"export_text"), _werte.text(&"export_kopiert" if kopiert else &"export_text_unterzeile")
			.format({"n": _werte.zahl(_stand.zeichen)}), kopiert, _ablauf.export_text_getippt.emit)
	_flaeche("Text", PlattformPort.TIPPFLAECHE_EXPORT_TEXT, PlattformPort.TIPP_TEXT_KOPIEREN, _werte.text(&"export_text"))


# Die Einträge kopieren und teilen nur über ihre Tippfläche; kommt der Tipp am Knopf an, fehlt sie: „nicht geklappt“.
func _messung_zeichnen() -> void:
	if _messung == null:
		return
	_kopf(_messung.sheet_titel)
	# Bei großer Schrift passt nicht alles ins Bild: Satz und Vorschau scrollen, Titel und Einträge stehen fest (Regel 25).
	var rolle := RollBereich.new(int(_masse.luecke))
	add_child(rolle)
	_spalte = rolle.inhalt()
	if _stand.ergebnis == EoSpielstandSheets.ERGEBNIS_GESCHEITERT:
		_zeile(_werte.text(&"export_gescheitert"))
	_zeile(_messung.sheet_satz, true)
	_vorschau_zeichnen()
	var nicht_moeglich: Callable = _ablauf.messung_melden.bind(EoSpielstandSheets.ERGEBNIS_GESCHEITERT)
	var kopiert: bool = _stand.ergebnis == EoSpielstandSheets.ERGEBNIS_TEXT
	_eintrag("Text", _messung.kopieren, _messung.kopiert if kopiert else _messung.zwischenablage, kopiert, nicht_moeglich)
	_flaeche("Text", PlattformPort.TIPPFLAECHE_MESSUNG_TEXT, PlattformPort.TIPP_TEXT_KOPIEREN, _messung.kopieren)
	var als_datei: bool = _stand.ergebnis == EoSpielstandSheets.ERGEBNIS_DATEI
	_eintrag("Datei", _messung.datei_teilen, _werte.text(&"export_als_datei") if als_datei else _stand.dateiname, als_datei,
			nicht_moeglich)
	_flaeche("Datei", PlattformPort.TIPPFLAECHE_MESSUNG_DATEI, PlattformPort.TIPP_DATEI_SICHERN, _stand.dateiname)


# Die ersten Zeilen des Texts auf eigener Fläche.
func _vorschau_zeichnen() -> void:
	var l: Label = _label(_stand.text.left(_messung.vorschau_zeichen), false)
	l.name = "Vorschau"
	l.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY
	l.max_lines_visible = _messung.vorschau_zeilen
	l.add_theme_font_size_override(&"font_size", _messung.vorschau_schrift)
	l.add_theme_font_override(&"font", _mono())
	var grund := StyleBoxFlat.new()
	grund.bg_color = _messung.vorschau_grund
	grund.set_content_margin_all(_messung.vorschau_rand)
	l.add_theme_stylebox_override(&"normal", grund)
	_spalte.add_child(l)


func _mono() -> Font:
	var mono := SystemFont.new()
	mono.font_names = PackedStringArray(["monospace"])
	return mono


func _import_zeichnen() -> void:
	_kopf(_meldungen.vergleich_text(&"import_titel"))
	if _stand.grund != &"":
		_zeile(_meldungen.grund_text(_stand.grund))
	if _stand.ergebnis == EoSpielstandSheets.ERGEBNIS_GESCHEITERT:
		_zeile(_werte.text(&"import_gescheitert"))
	if _stand.wartet:
		_zeile(_werte.text(&"wird_importiert"))
	_zeile(_meldungen.vergleich_text(&"import_hinweis"), true)
	_eintrag("Datei", _meldungen.vergleich_text(&"import_datei"), _werte.text(&"import_datei_unterzeile"), false,
			_ablauf.import_datei_getippt.emit)
	_flaeche("Datei", PlattformPort.TIPPFLAECHE_IMPORT_DATEI, PlattformPort.TIPP_DATEI_WAEHLEN,
			_meldungen.vergleich_text(&"import_datei"))
	_eintrag("Text", _meldungen.vergleich_text(&"import_text"), _werte.text(&"import_text_unterzeile"), false,
			_ablauf.text_oeffnen)


func _text_zeichnen() -> void:
	_kopf(_meldungen.vergleich_text(&"import_text"))
	_zeile(_werte.text(&"text_hinweis"), true)
	_feld = TextEdit.new()
	_feld.name = "Feld"
	_feld.custom_minimum_size.y = _werte.feld_h
	_feld.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	_feld.add_theme_font_size_override(&"font_size", _werte.feld_schrift)
	_feld.add_theme_font_override(&"font", _mono())
	_feld.editable = not _stand.wartet
	add_child(_feld)
	_zeichen = _zeile("", true)
	_zeichen.name = "Zeichen"
	if _plattform == null:
		_feld.text = _stand.text
		_feld.text_changed.connect(func() -> void: _auf_szenen_text(_feld.text))
	else:
		_feld_fuer_html_feld()
	_pruefen = _knopfzeile(_werte.text(&"wird_geprueft" if _stand.wartet else &"pruefen"), _ablauf.pruefen, false)
	# Schließt der Tipp die Tastatur, rückt das Sheet nach unten, bevor der Finger loslässt: darum wirkt schon das Drücken.
	for b: Button in _pruefen.get_parent().get_children():
		b.action_mode = BaseButton.ACTION_MODE_BUTTON_PRESS
	_text_zustand()


# Wie das Namensfeld im Gründungsblatt: Das Feld der Szene bekommt nie den Godot-Fokus, sonst verlöre ihn das HTML-Feld.
func _feld_fuer_html_feld() -> void:
	_feld.virtual_keyboard_enabled = false
	_feld.focus_mode = Control.FOCUS_NONE
	_feld.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var tipp := Control.new()
	tipp.name = "Tipp"
	tipp.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	tipp.gui_input.connect(func(event: InputEvent) -> void:
		var maus: InputEventMouseButton = event as InputEventMouseButton
		if maus != null and maus.pressed and maus.button_index == MOUSE_BUTTON_LEFT:
			feld_tippen())
	_feld.add_child(tipp)


func _vergleich_zeichnen() -> void:
	_kopf(_meldungen.vergleich_text(&"import_titel"))
	_netz_zeile = _zeile(_netz_text)
	_netz_zeile.name = "Netz"
	_netz_zeile.visible = _live.is_valid() and not _live.call()
	var trenner: String = _meldungen.vergleich_text(&"trenner")
	for v: SpielstandLesesicht.VergleichsZeile in SpielstandLesesicht.new(null, null, null).vergleichszeilen(_stand.pruefung):
		var teile: PackedStringArray = [_meldungen.vergleich_text(v.stand),
				_werte.text(&"spielzeit").format({"dauer": _dauer(v.spielzeit_s)}),
				_werte.text(&"gesichert").format({"zeit": _zeit(v.sicherungszeit)})]
		if v.aelter:
			teile.append(_meldungen.vergleich_text(&"aelter"))
		_zeile(trenner.join(teile))
	_streifen(_meldungen.vergleich_text(&"ersetzen"), &"wird_ersetzt")


func _neue_welt_zeichnen() -> void:
	_kopf(_meldungen.eintrag_text(SpielstandLesesicht.EINTRAG_NEUE_WELT))
	_zeile(_meldungen.vergleich_text(&"trenner").join(_stand.reederei))
	_streifen(_meldungen.eintrag_text(SpielstandLesesicht.EINTRAG_NEUE_WELT), &"wird_angelegt")


# Rettungs-Eintrag, Frage mit Folge und Satz zur Unumkehrbarkeit, Knopfzeile mit Umriss (SL3 A, B1, B2).
func _streifen(ausfuehren: String, wartetext: StringName) -> void:
	_eintrag("ZuerstExportieren", _meldungen.vergleich_text(&"zuerst_exportieren"), "", false,
			_ablauf.zuerst_exportieren_getippt.emit)
	_zeile(_meldungen.vergleich_text(&"streifen_frage"))
	_zeile(_meldungen.vergleich_text(&"streifen_folge"), true)
	_zeile(_meldungen.vergleich_text(&"streifen_unumkehrbar"), true)
	_knopfzeile(_werte.text(wartetext) if _stand.wartet else ausfuehren, _ablauf.bestaetigen, true)


func _kopf(titel: String) -> void:
	add_theme_constant_override(&"separation", int(_masse.luecke))
	var kopf := HBoxContainer.new()
	kopf.name = "Kopf"
	kopf.custom_minimum_size.y = _masse.titel_h
	kopf.add_theme_constant_override(&"separation", int(_masse.luecke))
	add_child(kopf)
	if _zurueck.is_valid():
		var z := Button.new()
		z.name = "Zurueck"
		z.flat = true
		z.text = _werte.text(&"zurueck")
		z.custom_minimum_size = Vector2(_masse.bedien_min, _masse.titel_h)
		z.add_theme_font_size_override(&"font_size", _meldungen.text_groesse)
		z.pressed.connect(_zurueck)
		_sperren(z, _stand.wartet)
		kopf.add_child(z)
	var l := _label(titel, false)
	l.name = "Titel"
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	kopf.add_child(l)


func _zeile(text: String, leise: bool = false) -> Label:
	var l: Label = _label(text, leise)
	l.name = "Zeile%d" % _zeilen
	_zeilen += 1
	_spalte.add_child(l)
	return l


func _label(text: String, leise: bool) -> Label:
	var l := Label.new()
	l.text = text
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_font_size_override(&"font_size", _meldungen.text_groesse)
	l.add_theme_color_override(&"font_color", _werte.schrift_leise if leise else _meldungen.schrift)
	return l


func _eintrag(knoten: String, titel: String, unterzeile: String, gekerbt: bool, tat: Callable) -> void:
	var b := Button.new()
	b.name = knoten
	b.text = titel + _meldungen.vergleich_text(&"pfeil")
	if not unterzeile.is_empty():
		b.text += "\n" + unterzeile
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	b.custom_minimum_size.y = _masse.eintrag_h
	b.add_theme_font_size_override(&"font_size", _meldungen.text_groesse)
	b.pressed.connect(func() -> void: tat.call())
	var text: String = b.text
	b.resized.connect(func() -> void: _eintrag_umbrechen(b, text))
	_sperren(b, _stand.wartet)
	add_child(b)
	if gekerbt:
		var k := Kerbe.new()
		k.name = "Kerbe"
		k.farbe = _werte.schrift_leise
		k.dicke = _werte.umriss
		k.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(k)
		k.set_anchors_and_offsets_preset(Control.PRESET_CENTER_RIGHT)
		k.offset_left = -float(_werte.kerbe_b) - _masse.rand_ui
		k.offset_right = -_masse.rand_ui
		k.offset_top = -float(_werte.kerbe_h) / 2.0
		k.offset_bottom = float(_werte.kerbe_h) / 2.0


# Setzt den Umbruch von [param text] nach der Breite des Eintrags: Den automatischen Umbruch zählt der Web-Build nicht in die
# Höhe der Schaltfläche, die letzte Zeile fehlte dann (Dateiname bei 200 %).
func _eintrag_umbrechen(b: Button, text: String) -> void:
	var breite: float = b.size.x - b.get_theme_stylebox(&"normal").get_minimum_size().x
	var neu: String = umbrechen(text, b.get_theme_font(&"font"), b.get_theme_font_size(&"font_size"), breite)
	if b.text != neu:
		b.text = neu


## [param text] mit Zeilenumbrüchen nach Leerzeichen und Bindestrichen, sodass jede Zeile in [param breite] passt. Ein
## einzelnes Wort, das breiter ist, bleibt ganz.
static func umbrechen(text: String, schrift: Font, groesse: int, breite: float) -> String:
	if breite <= 0.0:
		return text
	var fertig: PackedStringArray = []
	for absatz: String in text.split("\n"):
		var zeile: String = ""
		for wort: String in absatz.replace(" ", " \n").replace("-", "-\n").split("\n", false):
			var laenger: String = zeile + wort
			if not zeile.is_empty() and schrift.get_string_size(
					laenger.strip_edges(false), HORIZONTAL_ALIGNMENT_LEFT, -1, groesse).x > breite:
				fertig.append(zeile.strip_edges(false))
				laenger = wort
			zeile = laenger
		fertig.append(zeile.strip_edges(false))
	return "\n".join(fertig)


# Merkt die Tippfläche [param kennung] über dem Eintrag [param knoten] vor; ein gesperrter Eintrag bekommt keine.
func _flaeche(knoten: String, kennung: int, art: StringName, beschriftung: String) -> void:
	var f := Flaeche.new()
	f.kennung = kennung
	f.art = art
	f.knopf = get_node(knoten)
	f.beschriftung = beschriftung
	if not f.knopf.disabled:
		_flaechen.append(f)


func _flaeche_nachfuehren(f: Flaeche) -> void:
	var rechteck: Rect2 = f.knopf.get_global_rect()
	if not rechteck.has_area() or (f.gemeldet and rechteck == f.rechteck):
		return
	f.rechteck = rechteck
	if f.gemeldet:
		_plattform.tippflaeche_bewegen(f.kennung, rechteck)
		return
	f.gemeldet = true
	_plattform.tippflaeche_setzen(f.kennung, f.art, rechteck, f.beschriftung, _flaechen_inhalt.call(f.kennung))


func _flaeche_entfernen(f: Flaeche) -> void:
	if not f.gemeldet:
		return
	f.gemeldet = false
	_plattform.tippflaeche_entfernen(f.kennung)
	_druck_zeigen(f, false)


# Das HTML-Element fängt die Berührung ab: Der Eintrag zeigt den Druck, den der Port meldet.
func _auf_druck(kennung: int, gedrueckt: bool) -> void:
	for f: Flaeche in _flaechen:
		if f.kennung == kennung and f.gemeldet:
			_druck_zeigen(f, gedrueckt)


func _druck_zeigen(f: Flaeche, gedrueckt: bool) -> void:
	if gedrueckt:
		f.knopf.add_theme_stylebox_override(&"normal", f.knopf.get_theme_stylebox(&"pressed"))
	else:
		f.knopf.remove_theme_stylebox_override(&"normal")


# Zwei halbe Knöpfe: „Abbrechen“ links, der Primärknopf rechts, unumkehrbar als Umriss ohne Füllung. Liefert den rechten.
func _knopfzeile(text: String, tat: Callable, umriss: bool) -> Button:
	var reihe := HBoxContainer.new()
	reihe.name = "Knoepfe"
	reihe.add_theme_constant_override(&"separation", int(_masse.luecke))
	add_child(reihe)
	for i: int in 2:
		var b := Button.new()
		b.name = "Ausfuehren" if i == 1 else "Abbrechen"
		b.text = text if i == 1 else _meldungen.vergleich_text(&"abbrechen")
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.size_flags_stretch_ratio = 1.0
		b.clip_text = true
		b.custom_minimum_size.y = _masse.knopf_h
		b.add_theme_font_size_override(&"font_size", _meldungen.text_groesse)
		b.pressed.connect(tat if i == 1 else _ablauf.abbrechen)
		b.disabled = _stand.wartet
		if i == 0:
			_sperren(b, _stand.wartet)
		elif umriss:
			_umriss_setzen(b)
		reihe.add_child(b)
	return reihe.get_child(1)


func _sperren(b: Button, gesperrt: bool) -> void:
	b.disabled = gesperrt
	b.modulate.a = _meldungen.gesperrt_deckkraft if gesperrt else 1.0


func _umriss_setzen(b: Button) -> void:
	var stil := StyleBoxFlat.new()
	stil.draw_center = false
	stil.border_color = _werte.schrift_leise
	stil.set_border_width_all(_werte.umriss)
	stil.set_corner_radius_all(int(_masse.sheet_radius))
	for zustand: StringName in [&"normal", &"hover", &"pressed", &"disabled"]:
		b.add_theme_stylebox_override(zustand, stil)


func _zeit(unix_s: int) -> String:
	return _werte.zeit(unix_s, _zeitzone_min) if unix_s != 0 else _meldungen.vergleich_text(&"unbekannt")


# Dauer seit der Gründung; -1 ist „unbekannt“ (Spielstand Regel 4).
func _dauer(spielzeit_s: int) -> String:
	return _meldungen.spielzeit_text(spielzeit_s) if spielzeit_s >= 0 else _meldungen.vergleich_text(&"unbekannt")


func _auf_szenen_text(text: String) -> void:
	_ablauf.text_setzen(text)
	_text_zustand()


func _auf_text(text: String) -> void:
	if _eingabe_offen:
		_auf_szenen_text(text)


func _auf_beendet(_grund: StringName) -> void:
	_eingabe_schliessen()


# Zeichenzahl und „Prüfen“ nach dem Text; mit Port zeigt das Feld der Szene nur den Anfang.
func _text_zustand() -> void:
	if _plattform != null:
		_feld.text = _stand.text.left(_werte.vorschau_zeichen)
	_zeichen.text = _werte.text(&"zeichen").format({"n": _werte.zahl(_stand.text.length())})
	_sperren(_pruefen, _stand.wartet or _stand.text.strip_edges().is_empty())
	if _stand.wartet:
		_pruefen.modulate.a = 1.0


func _eingabe_oeffnen() -> void:
	if _eingabe_offen:
		return
	_eingabe_offen = true
	_offenes_rechteck = _feld.get_global_rect()
	_plattform.texteingabe_oeffnen(FELDART, _stand.text, _offenes_rechteck)


func _eingabe_schliessen() -> void:
	if not _eingabe_offen:
		return
	_eingabe_offen = false
	_plattform.texteingabe_schliessen()
