## Inhalt des Sheets auf den Treffer Kerbe (Entscheidungs-Oberfläche Story 028; GDD entscheidungs-oberflaeche.md Regel 17,
## Zeile „Kerbe (Nachweis)“; GDD nachweis.md Regel 4 und Game Feel „Tipp auf die Kerbe“; Karte Regel 15). Zeigt je
## gemeldetem Nachweis-Eintrag eine [Ergebniskarte] untereinander; liegen zwei Kerben im Trefferradius, stehen beide Karten.
##
## Die Daten kommen über einen Leser `func(snapshot: Snapshot) -> Array[Ergebniskarte.Daten]` aus der Lesesicht des
## Nachweises (der Host gleicht die Log-Positionen des Treffers mit den Eingriffs-IDs ab). Das Sheet ruft weder Karte noch
## Kern, sendet kein Kommando und spielt keinen Ton. Die Karten werden beim ersten [method aktualisieren] gebaut und stehen
## danach mit Endwerten da (kein Hochzählen, kein Tween); ein neues Öffnen baut ein neues Sheet.
##
## Nur Karten mit Kerbe sind antippbar (Nachweis Regel 4): ein Tipp meldet [signal karte_angetippt]; Karten ohne Kerbe
## lassen Tipps durch ([member Control.MOUSE_FILTER_IGNORE] aus [Ergebniskarte]).
##
## Unter der Karte einer bestehenden eigenen Linie steht „Zur Linie“ (Regel 17, Entscheidung des Nutzers 2026-12-22): Die
## Kerbe gewinnt den Tipp und kann eine kurze Linie ganz verdecken. Mehrere Karten derselben Linie teilen sich den Knopf
## unter der letzten.
class_name ErgebniskartenSheet
extends VBoxContainer

## Tipp auf die Karte Nummer [param index] (Reihenfolge der Log-Positionen des Treffers); nur Karten mit Kerbe melden.
## Die [Oberflaeche] zeigt darauf die Bahn auf der Karte (Nachweis Regel 4 „Liste → Karte“).
signal karte_angetippt(index: int)
## Tipp auf „Zur Linie“ unter einer Karte der Linie [param linie_id].
signal zur_linie(linie_id: int)

var _werte: ErgebniskarteWerte
var _leser: Callable
var _texte: SchiffsPanel.Texte
var _karten: Array[Ergebniskarte] = []
var _gebaut: bool = false
# Weg in dp, ab dem ein Druck auf eine Karte Wischen ist, sein Aufsetzpunkt im Bild und der größte Abstand davon.
var _wisch_ab: float
var _druck_ort: Vector2 = Vector2.ZERO
var _druck_weg: float = INF


## Baut das leere Sheet mit [param werte] (Farben und Größen der Ergebniskarte) und dem Leser [param leser]
## (`func(snapshot: Snapshot) -> Array[Ergebniskarte.Daten]`); ungültig: das Sheet bleibt leer.
## [param texte] gibt Wort und Höhe von „Zur Linie“ (dieselben wie im Schiffs-Panel); null: ohne den Knopf.
## [param wisch_ab] (`zug_ab`): Ab so viel Weg in dp ist ein Druck auf eine Karte kein Tipp mehr.
func _init(werte: ErgebniskarteWerte, leser: Callable, texte: SchiffsPanel.Texte = null, wisch_ab: float = INF) -> void:
	_wisch_ab = wisch_ab
	_werte = werte
	_leser = leser
	_texte = texte
	name = &"ErgebniskartenSheet"
	mouse_filter = Control.MOUSE_FILTER_PASS
	if werte != null:
		add_theme_constant_override(&"separation", werte.abstand)


## Baut beim ersten Aufruf je Eintrag des Lesers eine Karte aus [param snapshot]; spätere Aufrufe ändern nichts.
func aktualisieren(snapshot: Snapshot) -> void:
	if _gebaut:
		return
	_gebaut = true
	if _werte == null or not _leser.is_valid():
		return
	var daten: Array = _leser.call(snapshot)
	var rolle := RollBereich.new(_werte.abstand)
	add_child(rolle)
	var letzte: Dictionary[int, int] = {}
	for i: int in daten.size():
		letzte[(daten[i] as Ergebniskarte.Daten).linie_id] = i
	for i: int in daten.size():
		var karte: Ergebniskarte = Ergebniskarte.new(_werte, daten[i] as Ergebniskarte.Daten)
		karte.name = StringName("Ergebniskarte%d" % i)
		if karte.ist_antippbar():
			karte.gui_input.connect(_auf_eingabe.bind(i))
		rolle.inhalt().add_child(karte)
		_karten.append(karte)
		var linie: int = (daten[i] as Ergebniskarte.Daten).linie_id
		if _texte != null and linie != SchiffsPanel.LINIE_KEINE and letzte[linie] == i:
			rolle.inhalt().add_child(_linien_knopf(linie, i))


## Die gebauten Karten in der Reihenfolge des Treffers.
func karten() -> Array[Ergebniskarte]:
	return _karten


func _linien_knopf(linie: int, index: int) -> Button:
	var b: Button = Button.new()
	b.name = StringName("ZurLinie%d" % index)
	b.text = _texte.f("zur_linie")
	b.custom_minimum_size = Vector2(_texte.knopf_h, _texte.knopf_h)
	b.add_theme_font_size_override(&"font_size", _werte.groesse_satz)
	b.add_theme_color_override(&"font_color", _werte.schrift)
	b.pressed.connect(func() -> void: zur_linie.emit(linie))
	return b


# Meldet einen Tipp auf die Karte [param index] beim Loslassen, wenn der Finger nicht gewischt hat. Berührungen kommen als
# nachgebildete Maus (ADR-0007 §7); `InputEventScreenTouch` zählt nicht, sonst wäre es ein zweiter Tipp.
func _auf_eingabe(ereignis: InputEvent, index: int) -> void:
	var maus: InputEventMouse = ereignis as InputEventMouse
	if maus == null:
		return
	# Im Bild gemessen: Beim Scrollen wandert die Karte mit dem Finger.
	var ort: Vector2 = _karten[index].get_global_transform() * maus.position
	var m: InputEventMouseButton = ereignis as InputEventMouseButton
	if m != null and m.pressed and m.button_index == MOUSE_BUTTON_LEFT:
		_druck_ort = ort
		_druck_weg = 0.0
		return
	_druck_weg = maxf(_druck_weg, _druck_ort.distance_to(ort))
	if m != null and m.button_index == MOUSE_BUTTON_LEFT:
		if _druck_weg < _wisch_ab and not m.canceled:
			karte_angetippt.emit(index)
		_druck_weg = INF
