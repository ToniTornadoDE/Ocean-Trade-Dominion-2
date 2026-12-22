## Zeichenknoten des Brennpunkt-Sheets (EO Story 023 Teil C; GDD Entscheidungs-Oberfläche Regeln 8 und 10, Edge Cases).
##
## Einfacher Knoten über der Logik [BrennpunktSheet]: Hinweiszeile („Hier klemmt nichts mehr.“), bei einem Brennpunkt
## mit Hafen der Listeneintrag „Hafen ansehen“ direkt über dem ersten Feld (Regel 8), je Maßnahme ein Feld mit Zeile 1
## Name und Zeile 2 Prognose-Inhalt ([PrognoseZeile.Inhalt]) und der Primärknopf („Maßnahme bestätigen“). Der Knoten
## besitzt keinen Zustand: Er reicht Tipps an das Sheet und zeichnet, was dessen Abfragen liefern. Die Wurzel ruft
## [method aktualisieren] je Bild.
class_name EoBrennpunktSheetKnoten
extends VBoxContainer

## Sprachschlüssel des Listeneintrags „Hafen ansehen“ (GDD Entscheidungs-Oberfläche Regel 8).
const S_HAFEN_ANSEHEN: StringName = &"eo_hafen_ansehen"
## Schlüssel der Standardbeschriftung des Primärknopfs („Maßnahme bestätigen“).
const S_BESTAETIGEN: StringName = &"bm_bestaetigen"
## Abstand der Hervorhebung zur Prognose-Zeile in dp (`design/ux/einstieg.md`, EI-UX-AC-9).
const UMRISS_ABSTAND: float = 4.0

## „Hafen ansehen“ wurde getippt; [param hafen] ist die Kennung des Hafens des Brennpunkts.
signal hafen_ansehen(hafen: int)
## Die gewählte, noch nicht bestätigte Prognose hat sich geändert ([method BrennpunktSheet.prognose_wahl]); die Wurzel
## reicht sie an [method Karte.prognose_wahl]. Feuert nur bei Änderung des Tripels, nicht je Bild.
signal prognose_wahl_geaendert(art: StringName, kennung: int, stufe_idx: int)

var _sheet: BrennpunktSheet
var _prognose: Callable
var _zeit_ms: Callable
var _texte: Callable
var _hinweis: Label
var _hafen: Button = null
var _felder: Array[Button] = []
var _knopf: Button
var _snapshot: Snapshot = null
var _heimathafen: Callable = Callable()
var _gemeldete_wahl: Array = [Karte.WAHL_KEINE, -1, 0]


## [param sheet]: geöffnete Logik. [param prognose]: `func(snapshot: Snapshot) -> PrognoseLesesicht` (darf `null`
## liefern). [param zeit_ms]: `func() -> int`. [param texte]: `func(schluessel: StringName) -> String`.
func _init(sheet: BrennpunktSheet, prognose: Callable, zeit_ms: Callable, texte: Callable) -> void:
	name = "BrennpunktSheet"
	_sheet = sheet
	_prognose = prognose
	_zeit_ms = zeit_ms
	_texte = texte
	_hinweis = Label.new()
	_hinweis.name = "Hinweis"
	add_child(_hinweis)
	var bp: Brennpunkt = sheet.brennpunkt()
	if bp != null and bp.hafen != 0:
		_hafen = Button.new()
		_hafen.name = "HafenAnsehen"
		_hafen.text = String(texte.call(S_HAFEN_ANSEHEN)) if texte.is_valid() else String(S_HAFEN_ANSEHEN)
		var h: int = bp.hafen
		_hafen.pressed.connect(func() -> void: hafen_ansehen.emit(h))
		add_child(_hafen)
	for i: int in sheet.feld_zahl():
		var f := Button.new()
		f.name = "Feld%d" % i
		# Der gedrückte Stand zeigt die Wahl; ohne `toggle_mode` verwirft der Button ihn.
		f.toggle_mode = true
		f.pressed.connect(_feld_getippt.bind(i))
		add_child(f)
		_felder.append(f)
	_knopf = Button.new()
	_knopf.name = "Bestaetigen"
	# AC-44: „Maßnahme bestätigen“ darf zweizeilig umbrechen; die Schriftgröße bleibt die des Themes (K9).
	_knopf.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_knopf.pressed.connect(_bestaetigen)
	add_child(_knopf)
	sheet.geaendert.connect(zeichnen)


## Setzt die Maße (GDD Formel `bedien_h`, `liste_min`): Felder [param zeile_h] hoch, „Hafen ansehen“ als Listeneintrag
## [param liste_h] hoch, der Primärknopf [param knopf_h] hoch; der Inhalt steht unten im Sheet (Knopfzeile zuletzt).
func masse_setzen(knopf_h: float, zeile_h: float, liste_h: float) -> void:
	alignment = BoxContainer.ALIGNMENT_END
	for f: Button in _felder:
		f.custom_minimum_size.y = zeile_h
	if _hafen != null:
		_hafen.custom_minimum_size.y = liste_h
	_knopf.custom_minimum_size.y = knopf_h


# Beschriftung des Primärknopfs: der Ersatztext des Kommandowegs (etwa „Netz holt auf“), sonst „Maßnahme bestätigen“;
# leer bei gelöstem Brennpunkt (wie LinienPanel `_knopf_beschriftung`).
func _knopf_beschriftung() -> String:
	if _sheet.geloest():
		return ""
	var ersatz: String = _sheet.knopf_text()
	if not ersatz.is_empty():
		return ersatz
	return String(_texte.call(S_BESTAETIGEN)) if _texte.is_valid() else String(S_BESTAETIGEN)


## Neuer Snapshot [param snapshot] (je Bild): reicht ihn mit der Zeit an das Sheet und zeichnet neu.
func aktualisieren(snapshot: Snapshot) -> void:
	_snapshot = snapshot
	var jetzt: int = _zeit_ms.call()
	if snapshot != null:
		_sheet.snapshot(snapshot, jetzt)
	_sheet.aktualisieren(jetzt)
	zeichnen()


## Zeichnet Hinweis, Felder (Name und Prognose-Zeile), „Hafen ansehen“ und den Primärknopf aus dem Sheet.
func zeichnen() -> void:
	var jetzt: int = _zeit_ms.call()
	var sicht: PrognoseLesesicht = null
	if _prognose.is_valid() and _snapshot != null:
		sicht = _prognose.call(_snapshot) as PrognoseLesesicht
	_hinweis.text = _sheet.hinweis_text()
	_hinweis.visible = _sheet.geloest()
	if _hafen != null:
		_hafen.disabled = _sheet.verweise_gesperrt()
	for i: int in _felder.size():
		var zeile2: String = _sheet.prognose_inhalt(i, sicht, jetzt).text
		# Zeile 1: bei gesetzt/gesperrt der Text des Kommandowegs, sonst der Name der Maßnahme (Regel 16).
		var zeile1: String = _sheet.feld_text(i)
		if zeile1.is_empty():
			zeile1 = _sheet.feld_name(i)
		_felder[i].text = zeile1 + ("\n" + zeile2 if zeile2 != "" else "")
		_felder[i].disabled = _sheet.feld_gesperrt(i) or _sheet.geloest()
		_felder[i].set_pressed_no_signal(_sheet.gewaehlt(i))
	_knopf.text = _knopf_beschriftung()
	_knopf.disabled = _sheet.knopf() != KommandoWeg.Knopf.FREI
	_wahl_melden(sicht)


# Meldet die gewählte Prognose, wenn sich Art, Kennung oder Stufe geändert haben.
func _wahl_melden(sicht: PrognoseLesesicht) -> void:
	var heim: int = int(_heimathafen.call(_snapshot)) if _heimathafen.is_valid() and _snapshot != null else 0
	var wahl: Array = _sheet.prognose_wahl(sicht, heim)
	if wahl == _gemeldete_wahl:
		return
	_gemeldete_wahl = wahl
	prognose_wahl_geaendert.emit(wahl[0], wahl[1], wahl[2])


## Setzt die Quelle des Heimathafens `func(snapshot: Snapshot) -> int` für den Grundsatz-Bogen der gewählten Prognose
## (0 ohne Heimathafen).
func heimathafen_quelle_setzen(quelle: Callable) -> void:
	_heimathafen = quelle


## Rechteck von Zeile 2 (Prognose) des ersten Felds, das weder gesperrt noch gesetzt ist, in Bildschirm-dp: so breit wie
## der Inhalt des Felds und bis zur Unterkante der Textzeile. Der zweizeilige Text steht mittig im Feld, Zeile 2 beginnt
## also in der Mitte; das Rechteck beginnt [constant UMRISS_ABSTAND] tiefer (dort steht noch keine Schrift), damit der
## Umriss Zeile 1 nicht schneidet. Das gilt auch, solange Zeile 2 noch leer ist, damit die Lage nicht springt. Leer ohne solches Feld und vor dem
## ersten Layout.
func prognose_zeile_rechteck() -> Rect2:
	if _sheet.geloest():
		return Rect2()
	for i: int in _felder.size():
		if _sheet.feld_gesperrt(i) or _sheet.feld_gesetzt(i):
			continue
		var feld: Button = _felder[i]
		var r: Rect2 = feld.get_global_rect()
		if not feld.is_visible_in_tree() or r.size.x <= 0.0 or r.size.y <= 0.0:
			return Rect2()
		var stil: StyleBox = feld.get_theme_stylebox(&"normal")
		var links: float = stil.get_margin(SIDE_LEFT)
		var oben: float = stil.get_margin(SIDE_TOP)
		var mitte: float = r.position.y + (oben + r.size.y - stil.get_margin(SIDE_BOTTOM)) / 2.0
		var zeile_h: float = feld.get_theme_font(&"font").get_height(feld.get_theme_font_size(&"font_size"))
		return Rect2(r.position.x + links, mitte + UMRISS_ABSTAND, r.size.x - links - stil.get_margin(SIDE_RIGHT),
				zeile_h - UMRISS_ABSTAND)
	return Rect2()


## Das Logikobjekt dieses Knotens.
func sheet() -> BrennpunktSheet:
	return _sheet


func _feld_getippt(index: int) -> void:
	_sheet.tippen(index)
	zeichnen()


func _bestaetigen() -> void:
	_sheet.bestaetigen(_zeit_ms.call())
	zeichnen()
