## Inhalt des Sheets „Darstellung“ (EO Story 020; GDD Regeln 8, 24, 25, AC-46, AC-48; UX `kontor.md` Darstellung-Sheet,
## KO-12; `interaction-patterns.md` E9 Segment-Schalter, E4 Stufen-Chips; TR-oberflaeche-013).
##
## Ebene 2 aus dem Kontor; die Hülle ist ein [Sheet] der Art [constant Oberflaeche.DARSTELLUNG] ([method sheet]) ohne
## Knopfzeile. Unter `daumen_oben` stehen das Feld „Bewegung reduzieren“ (drei Segmente System / An / Aus), nur bei
## nicht lesbarer Systemgröße das Feld „Textgröße“ (Stufen aus `textgroesse_stufen`) und darunter eine Lesezeile zum
## Speicherort. Ein Tipp wirkt sofort über [GeraeteEinstellungen], ohne Bestätigen und ohne Kommando an den Kern.
## Wortlaute, Farben und Maße kommen aus [DarstellungSheet.Werte] (`assets/data/darstellung/darstellung.json`).
class_name DarstellungSheet
extends VBoxContainer

var _einstellungen: GeraeteEinstellungen = null
var _werte: Werte = null
var _segmente: Dictionary = {}
var _stufen: Dictionary = {}
var _schrift_feld: Array[Control] = []
var _lesezeile: Label = null


## Wortlaute, Farben und Maße des Sheets „Darstellung“. [method aus_text] prüft den Text der Wertedatei; fehlt ein Feld
## oder ist es ungültig, bleibt es bei `null` (kein stiller Ersatzwert).
##
## Schema: `textgroesse_stufen` (Liste ganzer Prozent, siehe [method GeraeteEinstellungen.stufen_gueltig]);
## in dp größer 0: `feld_h` (Feldhöhe 80, KO-OQ-8), `feldname_h` (18), `segment_h` (44, E9), `chip_h` (52, E4),
## `lesezeile_h` (18), `schrift_feld` (Schriftrolle Feld 15), `schrift_nebentext` (13); `chip_luecke` (dp, mindestens
## 0; Abstand der Stufen-Chips, damit sechs Chips auf 320 dp je 44 dp breit bleiben); Farben `schrift`, `kante`,
## `gewaehlt_grund`, `gewaehlt_schrift` (HTML); `texte` mit `bewegung`, `textgroesse`, `system`, `an`, `aus`,
## `nur_geraet`, `nur_bis_neuladen`.
class Werte:
	const _POSITIV: Array[String] = ["feld_h", "feldname_h", "segment_h", "chip_h", "lesezeile_h", "schrift_feld",
			"schrift_nebentext"]
	const _FARBEN: Array[String] = ["schrift", "kante", "gewaehlt_grund", "gewaehlt_schrift"]
	const _TEXTE: Array[String] = ["bewegung", "textgroesse", "system", "an", "aus", "nur_geraet", "nur_bis_neuladen"]

	## Stufen der Textgröße in Prozent (Tuning Knob `textgroesse_stufen`).
	var textgroesse_stufen: PackedInt32Array = PackedInt32Array()
	## Höhe eines Felds in dp.
	var feld_h: float = 0.0
	## Höhe des Feldnamens in dp.
	var feldname_h: float = 0.0
	## Höhe eines Segments in dp.
	var segment_h: float = 0.0
	## Höhe eines Stufen-Chips in dp.
	var chip_h: float = 0.0
	## Abstand zwischen zwei Stufen-Chips in dp.
	var chip_luecke: float = 0.0
	## Höhe der Lesezeile zum Speicherort in dp.
	var lesezeile_h: float = 0.0
	## Schriftrolle Feld bei 100 % in dp.
	var schrift_feld: float = 0.0
	## Schriftrolle Nebentext bei 100 % in dp.
	var schrift_nebentext: float = 0.0
	## Textfarbe.
	var schrift: Color = Color()
	## Kante eines nicht gewählten Segments.
	var kante: Color = Color()
	## Füllung eines gewählten Segments (KO-12: Knochenweiß).
	var gewaehlt_grund: Color = Color()
	## Text eines gewählten Segments (KO-12: Petrol).
	var gewaehlt_schrift: Color = Color()
	## Wortlaute nach Schlüssel.
	var texte: Dictionary = {}

	## Prüft [param roh] und liefert die Werte, sonst `null`.
	static func aus_text(roh: String) -> Werte:
		var daten: Variant = JSON.parse_string(roh)
		if not (daten is Dictionary):
			return null
		var d: Dictionary = daten
		var w := Werte.new()
		var stufen: Variant = d.get("textgroesse_stufen")
		if not (stufen is Array):
			return null
		for s: Variant in stufen:
			if not (s is float or s is int) or not is_equal_approx(float(s), roundf(float(s))):
				return null
			w.textgroesse_stufen.append(int(roundf(float(s))))
		if not GeraeteEinstellungen.stufen_gueltig(w.textgroesse_stufen):
			return null
		for feld: String in _POSITIV:
			var wert: Variant = d.get(feld)
			if not (wert is float or wert is int) or float(wert) <= 0.0:
				return null
			w.set(feld, float(wert))
		var luecke: Variant = d.get("chip_luecke")
		if not (luecke is float or luecke is int) or float(luecke) < 0.0:
			return null
		w.chip_luecke = float(luecke)
		for feld: String in _FARBEN:
			if not (d.get(feld) is String) or not Color.html_is_valid(d[feld]):
				return null
			w.set(feld, Color.html(d[feld]))
		var t: Variant = d.get("texte")
		if not (t is Dictionary):
			return null
		for schluessel: String in _TEXTE:
			if not (t.get(schluessel) is String) or String(t[schluessel]).is_empty():
				return null
			w.texte[schluessel] = t[schluessel]
		return w


## Übergibt Einstellungen und Werte; danach baut [method aufbauen] den Inhalt. Mehrfacher Aufruf verbindet nur
## einmal; ein freigegebenes Sheet trennt sich selbst (Methoden-Callables).
func einrichten(einstellungen: GeraeteEinstellungen, werte: Werte) -> void:
	if _einstellungen != null and _einstellungen != einstellungen:
		_trennen()
	_einstellungen = einstellungen
	_werte = werte
	if not _einstellungen.bewegung_geaendert.is_connected(_bei_bewegung):
		_einstellungen.bewegung_geaendert.connect(_bei_bewegung)
		_einstellungen.schrift_geaendert.connect(_bei_schrift)
		_einstellungen.speicherort_geaendert.connect(_bei_speicherort)


func _trennen() -> void:
	if _einstellungen.bewegung_geaendert.is_connected(_bei_bewegung):
		_einstellungen.bewegung_geaendert.disconnect(_bei_bewegung)
		_einstellungen.schrift_geaendert.disconnect(_bei_schrift)
		_einstellungen.speicherort_geaendert.disconnect(_bei_speicherort)


func _bei_bewegung(_reduziert: bool) -> void:
	_auffrischen()


func _bei_schrift(_faktor_pm: int) -> void:
	_auffrischen()


func _bei_speicherort(_nur_bis_neuladen: bool) -> void:
	_auffrischen()


## Neue Hülle des Sheets: ein Feld, mit Feld „Textgröße“ zwei, je [member Werte.feld_h] hoch, ohne Knopfzeile. Die
## [Oberflaeche] setzt sie als Ebene 2 aus dem Kontor auf.
static func sheet(einstellungen: GeraeteEinstellungen, werte: Werte) -> Sheet:
	var s := Sheet.new(Oberflaeche.DARSTELLUNG)
	s.n_felder = 2 if einstellungen.textgroesse_feld_sichtbar() else 1
	s.zeile_h = werte.feld_h
	s.mit_knopfzeile = false
	return s


## Rechtecke der drei Segmente im ersten Feld von [param huelle] (Reihenfolge wie [constant GeraeteEinstellungen.WAHLEN]).
static func segment_rechtecke(huelle: Sheet, werte: Werte, masse: OberflaecheMasse, bild: Dictionary,
		kf_oben: float) -> Array[Rect2]:
	return _zeile(huelle, 0, werte.segment_h, masse.luecke, GeraeteEinstellungen.WAHLEN.size(), werte, masse, bild,
			kf_oben)


## Rechtecke der Stufen-Chips im zweiten Feld von [param huelle]; leer, wenn das Sheet kein Feld „Textgröße“ hat.
static func stufen_rechtecke(huelle: Sheet, werte: Werte, masse: OberflaecheMasse, bild: Dictionary,
		kf_oben: float) -> Array[Rect2]:
	if huelle.n_felder < 2:
		return []
	return _zeile(huelle, 1, werte.chip_h, werte.chip_luecke, werte.textgroesse_stufen.size(), werte, masse, bild,
			kf_oben)


static func _zeile(huelle: Sheet, feld_index: int, h: float, luecke: float, anzahl: int, werte: Werte,
		masse: OberflaecheMasse, bild: Dictionary, kf_oben: float) -> Array[Rect2]:
	var felder: Array[Rect2] = []
	for e: Dictionary in huelle.bedienelemente(masse, bild, kf_oben):
		if e["name"] == Sheet.ELEMENT_FELD:
			felder.append(e["rect"])
	var feld: Rect2 = felder[feld_index]
	var b: float = (feld.size.x - float(anzahl - 1) * luecke) / float(anzahl)
	var liste: Array[Rect2] = []
	for i: int in anzahl:
		liste.append(Rect2(feld.position.x + float(i) * (b + luecke), feld.position.y + werte.feldname_h, b, h))
	return liste


## Baut den Inhalt neu: Feld „Bewegung reduzieren“, bei nicht lesbarer Systemgröße das Feld „Textgröße“, Lesezeile.
func aufbauen() -> void:
	for kind: Node in get_children():
		remove_child(kind)
		kind.queue_free()
	_segmente.clear()
	_stufen.clear()
	_schrift_feld.clear()
	if _einstellungen == null or _werte == null:
		return
	add_child(_feldname(_werte.texte["bewegung"]))
	var reihe := _reihe(&"Segmente", 0.0)
	for wahl: StringName in GeraeteEinstellungen.WAHLEN:
		var k := _knopf("Segment_" + String(wahl), _werte.texte[String(wahl)], _werte.segment_h)
		# Ein Tipp auf die gewählte Option schaltet den Knopf aus, ohne dass sich die Einstellung ändert.
		k.pressed.connect(func() -> void:
			_einstellungen.bewegung_waehlen(wahl)
			_auffrischen())
		_segmente[wahl] = k
		reihe.add_child(k)
	if _einstellungen.textgroesse_feld_sichtbar():
		add_child(_feldname(_werte.texte["textgroesse"]))
		var chips := _reihe(&"Stufen", _werte.chip_luecke)
		for stufe: int in _werte.textgroesse_stufen:
			var c := _knopf("Stufe_%d" % stufe, str(stufe), _werte.chip_h)
			c.pressed.connect(func() -> void:
				_einstellungen.textgroesse_waehlen(stufe)
				_auffrischen())
			_stufen[stufe] = c
			chips.add_child(c)
	_lesezeile = Label.new()
	_lesezeile.name = "Lesezeile"
	_lesezeile.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_lesezeile.custom_minimum_size.y = _werte.lesezeile_h
	_lesezeile.add_theme_color_override(&"font_color", _werte.schrift)
	add_child(_lesezeile)
	_auffrischen()


## Text der Lesezeile zum Speicherort.
func lesezeile_text() -> String:
	return _lesezeile.text if _lesezeile != null else ""


## Die gefüllte Wahl von „Bewegung reduzieren“; `&""` ohne Inhalt.
func segment_gewaehlt() -> StringName:
	for wahl: StringName in _segmente:
		if (_segmente[wahl] as Button).button_pressed:
			return wahl
	return &""


## Die gefüllte Stufe der Textgröße; 0 ohne Feld „Textgröße“.
func stufe_gewaehlt() -> int:
	for stufe: int in _stufen:
		if (_stufen[stufe] as Button).button_pressed:
			return stufe
	return 0


## Die Stufen des Felds „Textgröße“ in Reihenfolge; leer ohne Feld.
func stufen_angezeigt() -> PackedInt32Array:
	var liste := PackedInt32Array()
	for stufe: int in _stufen:
		liste.append(stufe)
	return liste


## Tippt das Segment [param wahl] an (wie ein Tipp des Spielers).
func segment_tippen(wahl: StringName) -> void:
	(_segmente[wahl] as Button).pressed.emit()


## Tippt die Stufe [param prozent] an (wie ein Tipp des Spielers).
func stufe_tippen(prozent: int) -> void:
	(_stufen[prozent] as Button).pressed.emit()


## Die aktuelle Größe der Schriftrolle Feld in diesem Sheet (dp).
func schrift_feld_dp() -> int:
	return schrift_dp(_werte.schrift_feld) if _werte != null else 0


## Größe der Schriftrolle mit [param basis_dp] bei 100 %, skaliert mit dem wirksamen Schriftfaktor (Regel 25).
func schrift_dp(basis_dp: float) -> int:
	return roundi(basis_dp * float(_einstellungen.schrift_faktor_pm()) / 1000.0)


func _feldname(text: String) -> Label:
	var l := Label.new()
	l.text = text
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size.y = _werte.feldname_h
	l.add_theme_color_override(&"font_color", _werte.schrift)
	_schrift_feld.append(l)
	return l


func _reihe(name_: StringName, luecke: float) -> EoUmbruchReihe:
	var r := EoUmbruchReihe.new()
	r.name = name_
	r.luecke = luecke if luecke > 0.0 else float(r.get_theme_constant(&"separation", &"HBoxContainer"))
	add_child(r)
	return r


func _knopf(name_: String, text: String, h: float) -> Button:
	var k := Button.new()
	k.name = name_
	k.text = text
	k.toggle_mode = true
	k.custom_minimum_size.y = h
	k.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for farbe: StringName in [&"font_color", &"font_hover_color"]:
		k.add_theme_color_override(farbe, _werte.schrift)
	for farbe: StringName in [&"font_pressed_color", &"font_hover_pressed_color"]:
		k.add_theme_color_override(farbe, _werte.gewaehlt_schrift)
	var flach := StyleBoxFlat.new()
	flach.bg_color = Color(0, 0, 0, 0)
	flach.border_color = _werte.kante
	flach.set_border_width_all(1)
	var voll := StyleBoxFlat.new()
	voll.bg_color = _werte.gewaehlt_grund
	for zustand: StringName in [&"normal", &"hover"]:
		k.add_theme_stylebox_override(zustand, flach)
	for zustand: StringName in [&"pressed", &"hover_pressed"]:
		k.add_theme_stylebox_override(zustand, voll)
	_schrift_feld.append(k)
	return k


func _auffrischen() -> void:
	if _lesezeile == null:
		return
	var wahl: StringName = _einstellungen.bewegung_wahl()
	for w: StringName in _segmente:
		(_segmente[w] as Button).set_pressed_no_signal(w == wahl)
	var prozent: int = _einstellungen.textgroesse_prozent()
	for s: int in _stufen:
		(_stufen[s] as Button).set_pressed_no_signal(s == prozent)
	var feld: int = schrift_dp(_werte.schrift_feld)
	for c: Control in _schrift_feld:
		c.add_theme_font_size_override(&"font_size", feld)
	_lesezeile.add_theme_font_size_override(&"font_size", schrift_dp(_werte.schrift_nebentext))
	_lesezeile.text = _werte.texte["nur_bis_neuladen" if _einstellungen.nur_bis_neuladen() else "nur_geraet"]
