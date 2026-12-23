## Ziehen und Wischen an Halbblatt und Logbuch (GDD `zeitraffer-rueckkehr-logbuch.md` Regeln 13 und 14, Game Feel
## „Halbblatt ziehen“, UI Requirements „Logbuch“; UX-Spec `design/ux/zeitraffer.md`, Interaction Map). Das Blatt folgt
## dem Finger 1:1. Beim Loslassen entscheidet ein Wischen (Weg und Tempo der letzten Bewegung) oder der Weg über
## `zieh_schwelle_pct` Prozent der Blatthöhe; sonst federt das Blatt in `feder_ms` ease-out zurück.
##
## Der Kopf nimmt den Zug über die ganze Breite an; beginnt er auf einem Knopf, bleibt ein Tipp ein Tipp, bis `ab`
## überschritten ist. In einer übergebenen Liste zählt nur ein Zug nach unten, wenn sie beim Aufsetzen ganz oben steht.
## Für den Zug hört die Klasse auf Touch und auf die echte Maus; aus Touch nachgebildete Mausereignisse überspringt sie.
##
## Hier steht auch, was auf dem Blatt ein Tipp ist ([method ist_tipp]): Ab `ab` Weg seit dem Aufsetzen ist es Ziehen oder
## Scrollen. Dafür zählt sie die Mausereignisse, auch die nachgebildeten, weil `gui_input` nur diese liefert.
class_name BlattZug
extends Node

## Das Blatt soll um [param dy] dp gegen seine Ruhelage versetzt stehen (nach unten positiv).
signal versatz_geaendert(dy: float)
## Losgelassen mit Wirkung: [param nach_unten] sagt, wohin.
signal ausgeloest(nach_unten: bool)

const _KEIN_FINGER: int = -1
const _MAUS: int = -2

## true: „Bewegung reduzieren“ gilt, das Blatt springt ohne Fahrt in die Ruhelage.
var reduziert: bool = false

var _blatt: Control
var _werte: ZeitrafferBildWerte
var _kopf_h: Callable
var _hoch: bool
var _liste: ScrollContainer
var _uhr: Callable = Time.get_ticks_msec
var _finger: int = _KEIN_FINGER
var _start_y: float = 0.0
var _ruhe_h: float = 0.0
var _zieht: bool = false
var _in_liste: bool = false
var _knopf: BaseButton = null
var _versatz: float = 0.0
var _feder: Tween = null
# Aufsetzpunkt der linken Taste und größter Abstand davon bis zum Loslassen; ohne Aufsetzen gibt es keinen Tipp.
var _tipp_start: Vector2 = Vector2.ZERO
var _tipp_weg: float = INF
# Letzte Lagen des Fingers als [ms, y], für das Tempo beim Loslassen.
var _spur: Array = []
# Uhrzeit des letzten Bilds und Dauer des Bilds davor in ms.
var _bild_ms: int = 0
var _bild_dauer_ms: int = 0


## [param blatt] ist das gezogene Blatt, [param kopf_h] `func() -> float` liefert die Höhe des Kopfs, [param hoch] erlaubt
## das Ziehen nach oben. [param liste] ist die Liste, aus der ein Zug nach unten gilt, wenn sie ganz oben steht; `null`: keine.
func _init(blatt: Control, werte: ZeitrafferBildWerte, kopf_h: Callable, hoch: bool, liste: ScrollContainer = null) -> void:
	name = "BlattZug"
	_blatt = blatt
	_werte = werte
	_kopf_h = kopf_h
	_hoch = hoch
	_liste = liste


## Ersetzt die Uhr (`func() -> int`, ms) für das Tempo beim Wischen. Für Tests.
func uhr_setzen(uhr: Callable) -> void:
	_uhr = uhr


## Versatz gegen die Ruhelage in dp, 0 in Ruhe.
func versatz() -> float:
	return _versatz


## Erlaubt ([param an]) oder verbietet das Ziehen nach oben.
func hoch_setzen(an: bool) -> void:
	_hoch = an


## true, wenn [param event] (aus `gui_input` eines Teils des Blatts) einen Tipp beendet: Loslassen der linken Taste, ohne
## dass der Finger seit dem Aufsetzen `ab` dp oder weiter vom Aufsetzpunkt weg war.
func ist_tipp(event: InputEvent) -> bool:
	var taste: InputEventMouseButton = event as InputEventMouseButton
	return taste != null and taste.button_index == MOUSE_BUTTON_LEFT and not taste.pressed and not taste.canceled \
			and _tipp_weg < _werte.zg_ab


## Bricht einen Zug ohne Wirkung ab und setzt das Blatt sofort in die Ruhelage.
func abbrechen() -> void:
	_finger = _KEIN_FINGER
	_zieht = false
	_knopf = null
	_feder_beenden()
	_versatz_setzen(0.0)


func _process(_delta: float) -> void:
	var jetzt_ms: int = int(_uhr.call())
	_bild_dauer_ms = jetzt_ms - _bild_ms
	_bild_ms = jetzt_ms


func _input(event: InputEvent) -> void:
	_tipp_verfolgen(event)
	if not _blatt.is_visible_in_tree():
		if _finger != _KEIN_FINGER or _versatz != 0.0:
			abbrechen()
		return
	if event is InputEventScreenTouch:
		var t: InputEventScreenTouch = event
		_druck(t.index, t.pressed, t.canceled, t.position)
	elif event is InputEventScreenDrag:
		_bewegung((event as InputEventScreenDrag).index, (event as InputEventScreenDrag).position.y)
	elif event is InputEventMouse and event.device == InputEvent.DEVICE_ID_EMULATION:
		# Der Zug läuft schon über das Touch-Ereignis; die nachgebildete Bewegung darf darunter nichts scrollen.
		if event is InputEventMouseMotion and _zieht:
			get_viewport().set_input_as_handled()
	elif event is InputEventMouseButton and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		var m: InputEventMouseButton = event
		_druck(_MAUS, m.pressed, m.canceled, m.position)
	elif event is InputEventMouseMotion:
		_bewegung(_MAUS, (event as InputEventMouseMotion).position.y)


# Läuft vor `gui_input` desselben Ereignisses, der Weg gilt dort also schon samt dem Loslassen.
func _tipp_verfolgen(event: InputEvent) -> void:
	var maus: InputEventMouse = event as InputEventMouse
	if maus == null:
		return
	var taste: InputEventMouseButton = event as InputEventMouseButton
	if taste != null and taste.button_index != MOUSE_BUTTON_LEFT:
		return
	if taste != null and taste.pressed:
		_tipp_start = maus.position
		_tipp_weg = 0.0
	else:
		_tipp_weg = maxf(_tipp_weg, _tipp_start.distance_to(maus.position))


func _druck(finger: int, gedrueckt: bool, verworfen: bool, ort: Vector2) -> void:
	if gedrueckt:
		if _finger == _KEIN_FINGER:
			_aufsetzen(finger, ort)
		return
	if finger != _finger or _finger == _KEIN_FINGER:
		return
	# Das Loslassen bleibt unverbraucht, damit der Viewport seinen Mausfokus löst.
	if not verworfen:
		_folgen(ort.y)
	var zog: bool = _zieht
	var tempo: float = _tempo()
	_finger = _KEIN_FINGER
	_zieht = false
	_knopf = null
	if not zog:
		return
	var richtung: int = 0 if verworfen else _richtung(tempo)
	if richtung == 0:
		_zurueckfedern()
		return
	# Erst die Ruhelage: Der Empfänger schließt das Blatt, das nächste Öffnen zeigt es an seinem Platz.
	_versatz_setzen(0.0)
	ausgeloest.emit(richtung > 0)


func _aufsetzen(finger: int, ort: Vector2) -> void:
	var lokal: Vector2 = _blatt.get_global_transform_with_canvas().affine_inverse() * ort
	if not Rect2(Vector2.ZERO, _blatt.size).has_point(lokal) or _verdeckt(ort):
		return
	_in_liste = _liste != null and _liste.get_rect().has_point(lokal)
	if _in_liste:
		if _liste.scroll_vertical > 0:
			return
	elif lokal.y > float(_kopf_h.call()):
		return
	_feder_beenden()
	_finger = finger
	_zieht = false
	_start_y = ort.y - _versatz
	# Hochgezogen ist das Blatt um den Versatz höher als in der Ruhelage.
	_ruhe_h = _blatt.size.y + minf(_versatz, 0.0)
	_knopf = _knopf_unter(_blatt, ort)
	_spur = [[int(_uhr.call()), ort.y]]


func _bewegung(finger: int, y: float) -> void:
	if finger == _finger and _finger != _KEIN_FINGER and _folgen(y):
		get_viewport().set_input_as_handled()


# Führt das Blatt dem Finger nach; true, wenn er zieht.
func _folgen(y: float) -> bool:
	var zug: float = y - _start_y
	if not _zieht:
		if absf(zug) < _werte.zg_ab:
			return false
		if _in_liste and zug < 0.0:
			# Der Finger scrollt die Liste; der Zug gehört ihr.
			_finger = _KEIN_FINGER
			return false
		_zieht = true
		if is_instance_valid(_knopf) and not _knopf.disabled:
			# Sperren und Freigeben verwirft den gehaltenen Druck; das Loslassen löst den Knopf dann nicht mehr aus.
			_knopf.disabled = true
			_knopf.disabled = false
		_knopf = null
	_spur.append([int(_uhr.call()), y])
	_versatz_setzen(zug if _hoch and not _in_liste else maxf(zug, 0.0))
	return true


# Tempo in dp/s über die letzten `fenster_ms`; nach unten positiv. Die Engine reicht Ereignisse gebündelt je Bild und ohne
# eigene Zeit weiter: Bei langen Bildern reicht das Fenster zwei Bilder zurück, und die Dauer zählt ein Bild weniger, denn um
# so viel kann die gemessene Zeit zu lang sein.
func _tempo() -> float:
	if _spur.is_empty():
		return 0.0
	var ende_ms: int = int(_uhr.call())
	var bild_ms: int = maxi(_bild_dauer_ms, ende_ms - _bild_ms)
	var letzter: Array = _spur.back()
	for p: Array in _spur:
		var dauer_ms: int = ende_ms - int(p[0])
		if dauer_ms <= maxi(_werte.zg_fenster_ms, 2 * bild_ms):
			return (float(letzter[1]) - float(p[1])) * 1000.0 / maxi(1, dauer_ms - bild_ms)
	return 0.0


# 1 nach unten, −1 nach oben, 0 ohne Wirkung.
func _richtung(tempo: float) -> int:
	if _versatz == 0.0:
		return 0
	var r: int = 1 if _versatz > 0.0 else -1
	if tempo * r >= _werte.zg_tempo and absf(_versatz) >= _werte.zg_weg:
		return r
	# Eine deutliche Gegenbewegung beim Loslassen hebt den Weg auf.
	if tempo * r <= -_werte.zg_tempo:
		return 0
	return r if RueckkehrHalbblatt.logbuch_schwelle_erreicht(roundi(absf(_versatz)), roundi(_ruhe_h),
			_werte.hb_zieh_schwelle_pct) else 0


# Über dem Blatt liegen Geschwister wie der Ladebildschirm; was dort Eingaben fängt, behält sie.
func _verdeckt(ort: Vector2) -> bool:
	var eltern: Node = _blatt.get_parent()
	for i: int in range(_blatt.get_index() + 1, eltern.get_child_count()):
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


func _zurueckfedern() -> void:
	if _versatz == 0.0:
		return
	if reduziert:
		_versatz_setzen(0.0)
		return
	_feder = create_tween()
	_feder.tween_method(_versatz_setzen, _versatz, 0.0, _werte.zg_feder_ms / 1000.0) \
			.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)


func _feder_beenden() -> void:
	if _feder != null:
		_feder.kill()
		_feder = null


func _versatz_setzen(dy: float) -> void:
	if dy == _versatz:
		return
	_versatz = dy
	versatz_geaendert.emit(dy)
