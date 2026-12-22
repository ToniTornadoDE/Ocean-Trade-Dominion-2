## Ziehen am Griff (GDD `entscheidungs-oberflaeche.md` Regeln 1 und 6, Formel `zieh_zu`, AC-7; UX `brennpunkt.md`,
## Interaktion „Griff oder Kopf“): Das Sheet folgt dem Finger nach unten 1:1. Beim Loslassen schließt es ab `zieh_zu`,
## darunter fährt es in `rueckfahrt_ms` ease-out zurück. Ziehen nach oben ändert nichts, Schwung gibt es nicht.
##
## Griff und Titelzeile (`griff_h` + `titel_h`) nehmen den Zug über die ganze Breite an. Beginnt er auf einem Knopf,
## bleibt ein Tipp ein Tipp: Erst ab `zug_ab` dp übernimmt der Zug, und der Knopf verliert seinen Druck.
## Die Klasse hört auf Touch und auf die echte Maus; aus Touch nachgebildete Mausereignisse überspringt sie. Das
## Loslassen bleibt unverbraucht, damit der Viewport seinen Mausfokus löst.
extends Node

## Der Versatz des Sheets nach unten hat sich geändert ([method versatz]).
signal versatz_geaendert
## Der Zug hat die Schwelle erreicht: Das Sheet soll schließen.
signal zugezogen

const _KEIN_FINGER: int = -1
## Kennung der Maus neben den Fingernummern ab 0.
const _MAUS: int = -2

## Maße der Oberfläche; ohne sie wirkt der Griff nicht.
var masse: OberflaecheMasse = null
## Unterer Rand der Safe Area in dp (`safe_u`).
var safe_u: float = 0.0

var _wurzel: Control
var _sheet: Control
var _frei: Callable
var _reduziert: Callable
var _finger: int = _KEIN_FINGER
var _start_y: float = 0.0
var _oben: float = 0.0
var _knopf: BaseButton = null
var _versatz: float = 0.0
var _rueckfahrt: Tween = null


## [param wurzel] ist die Oberfläche (ihre Höhe ist H), [param sheet] die gezogene Fläche darin. [param frei] ist
## `func() -> bool`: Nimmt die Oberfläche gerade Eingaben an? [param reduziert] ist `func() -> bool`: Bewegung reduziert?
func _init(wurzel: Control, sheet: Control, frei: Callable, reduziert: Callable) -> void:
	name = "SheetZug"
	_wurzel = wurzel
	_sheet = sheet
	_frei = frei
	_reduziert = reduziert


## Versatz des Sheets nach unten in dp, 0 in Ruhe.
func versatz() -> float:
	return _versatz


## Bricht Zug und Rückfahrt ab und stellt das Sheet ohne Bewegung an seinen Platz.
func abbrechen() -> void:
	_finger = _KEIN_FINGER
	_knopf = null
	_rueckfahrt_beenden()
	_versatz_setzen(0.0)


func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var t: InputEventScreenTouch = event
		_druck(t.index, t.pressed, t.canceled, _wurzel.make_input_local(t).position)
	elif event is InputEventScreenDrag:
		_bewegung(event.index, _wurzel.make_input_local(event).position.y)
	elif event.device == InputEvent.DEVICE_ID_EMULATION:
		# Der Zug läuft schon über das Touch-Ereignis; die nachgebildete Bewegung darf darunter nichts scrollen.
		if event is InputEventMouseMotion and _zieht():
			get_viewport().set_input_as_handled()
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		_druck(_MAUS, event.pressed, event.canceled, _wurzel.make_input_local(event).position)
	elif event is InputEventMouseMotion:
		_bewegung(_MAUS, _wurzel.make_input_local(event).position.y)


func _druck(finger: int, gedrueckt: bool, verworfen: bool, ort: Vector2) -> void:
	if gedrueckt:
		if _finger == _KEIN_FINGER and _trifft(ort):
			_rueckfahrt_beenden()
			_finger = finger
			_oben = _sheet.position.y - _versatz
			_start_y = ort.y - _versatz
			_knopf = _knopf_unter(_sheet, _wurzel.get_global_transform() * ort)
		return
	if finger != _finger:
		return
	if not verworfen:
		_bewegung(finger, ort.y)
	var zieht: bool = _zieht()
	_finger = _KEIN_FINGER
	_knopf = null
	if not zieht:
		return
	if not verworfen and masse.zieht_zu(_versatz, _wurzel.size.y, safe_u, _oben):
		zugezogen.emit()
		abbrechen()
	else:
		_zurueckfahren()


func _bewegung(finger: int, y: float) -> void:
	if finger != _finger or _finger == _KEIN_FINGER:
		return
	if not _frei.call():
		abbrechen()
		return
	var zug: float = maxf(y - _start_y, 0.0)
	if _knopf != null:
		if zug < masse.zug_ab:
			return
		if is_instance_valid(_knopf) and not _knopf.disabled:
			# Sperren und Freigeben verwirft den gehaltenen Druck; das Loslassen löst den Knopf dann nicht mehr aus.
			_knopf.disabled = true
			_knopf.disabled = false
		_knopf = null
	_versatz_setzen(zug)
	get_viewport().set_input_as_handled()


func _zieht() -> bool:
	return _finger != _KEIN_FINGER and _knopf == null


# Liegt [param ort] (lokal zur Oberfläche) auf Griff oder Titelzeile, ist die Eingabe frei und deckt nichts das Sheet ab?
func _trifft(ort: Vector2) -> bool:
	if masse == null or not _sheet.is_visible_in_tree() or not _frei.call():
		return false
	var kopf := Rect2(_sheet.position, Vector2(_sheet.size.x, minf(masse.griff_h + masse.titel_h, _sheet.size.y)))
	return kopf.has_point(ort) and not _verdeckt(_wurzel.get_global_transform() * ort)


# Über der Oberfläche liegen Geschwister wie das Logbuch; was dort Eingaben fängt, behält sie.
func _verdeckt(ort: Vector2) -> bool:
	var eltern: Node = _wurzel.get_parent()
	for i: int in range(_wurzel.get_index() + 1, eltern.get_child_count()):
		var c: Control = eltern.get_child(i) as Control
		if c != null and c.is_visible_in_tree() and c.mouse_filter == Control.MOUSE_FILTER_STOP \
				and c.get_global_rect().has_point(ort):
			return true
	return false


func _knopf_unter(knoten: Node, ort: Vector2) -> BaseButton:
	for kind: Node in knoten.get_children():
		var c: Control = kind as Control
		if c == null or not c.visible:
			continue
		if c is BaseButton and c.get_global_rect().has_point(ort):
			return c
		var tiefer: BaseButton = _knopf_unter(c, ort)
		if tiefer != null:
			return tiefer
	return null


func _zurueckfahren() -> void:
	if _versatz <= 0.0:
		return
	if masse.rueckfahrt_ms <= 0 or (_reduziert.is_valid() and _reduziert.call()):
		_versatz_setzen(0.0)
		return
	_rueckfahrt = create_tween()
	_rueckfahrt.tween_method(_versatz_setzen, _versatz, 0.0, masse.rueckfahrt_ms / 1000.0) \
			.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)


func _rueckfahrt_beenden() -> void:
	if _rueckfahrt != null:
		_rueckfahrt.kill()
		_rueckfahrt = null


func _versatz_setzen(wert: float) -> void:
	if wert == _versatz:
		return
	_versatz = wert
	versatz_geaendert.emit()
