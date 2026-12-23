## Eingabe im Lauf (Zeitraffer-Story 012; GDD Regeln 7, 8, 9 und UI Zugänglichkeit; UX-Spec `zeitraffer.md` Interaction
## Map, Accessibility; ADR-0009 §7/§10, ADR-0007 §7).
##
## - Tipp-Quellen im Lauf und Warten: Meldung „Tipp im Lauf“ der Karte ([method karte_tipp]), Tipp oder Klick auf den
##   Streifen, Tipp außerhalb der Kartenfläche ([method rand_zeiger]), Leertaste, Escape. Alle rufen [method ZeitrafferZustand.tipp] und damit denselben Übergang wie
##   [method ZeitrafferAbnehmer.tipp] (Story 005: Abmelden beim Zustandswechsel, dann Aufholen bzw. Einsetzen).
##   Escape im Aufholen bleibt wirkungslos (ZR-UX-E6).
## - Sperre: In Lauf, Warten und Aufholen ist [constant EingabeSperre.Grund.LAUF] gesetzt; die EO besitzt den Knoten.
##   Die angebundene Leiste ist unsichtbar, solange die Lauf-Sperre wirkt.
## - Lauf-Satz: genau einmal je Lauf (Warten → Lauf sagt nicht erneut an). Ein Kanal je Build: mit
##   `PlattformLage.ansage_ueber_host` über [method PlattformPort.live_ansage] (Live-Region Off), sonst über die
##   Live-Region mit `accessibility_live` = Polite.
## - Reduzierte Bewegung: Der wirksame Wert geht in die Zustandsmaschine (Story 004) und an den Streifen; solange er gilt,
##   ist der Streifen unsichtbar.
##
## Zeitraffer erhält keinen `KommandoPort`; diese Klasse ändert keinen Spielzustand.
class_name LaufEingabe
extends Node

## Der Lauf-Satz [param text] wurde über den Kanal des Builds angesagt.
signal lauf_satz_gesagt(text: String)

const _Z := ZeitrafferZustand.Zustand

var _zustand: ZeitrafferZustand
var _plattform: PlattformPort
var _sperre: EingabeSperre
var _werte: LaufEingabeWerte
var _live_region: Label
var _streifen: Logstreifen
# Tippfläche über dem Streifen ([method streifen_anbinden]); nimmt nur in Lauf und Warten Zeiger an.
var _tippflaeche: Control
var _leiste: Control
# Kartenfläche (`func() -> Rect2`); was außerhalb liegt, wertet die Karte nicht aus.
var _karten_flaeche: Callable = Callable()
# Finger, der im Lauf außerhalb der Kartenfläche aufsetzte (-1: keiner), und sein Ort.
var _rand_finger: int = -1
var _rand_start: Vector2
var _reduziert: bool = false
var _ansagen: int = 0


## Verbindet die Eingabe mit [param zustand], dem Ansage-Kanal [param plattform], der EO-Sperre [param sperre], den
## Werten [param werte] und der Live-Region [param live_region] (ein Label der Zeitraffer-Darstellung; nur Desktop
## spricht über sie).
func einrichten(zustand: ZeitrafferZustand, plattform: PlattformPort, sperre: EingabeSperre, werte: LaufEingabeWerte,
		live_region: Label) -> void:
	_zustand = zustand
	_plattform = plattform
	_sperre = sperre
	_werte = werte
	_live_region = live_region
	if _live_region != null:
		_live_region.accessibility_live = AccessibilityServer.LIVE_OFF if _ueber_host() \
				else AccessibilityServer.LIVE_POLITE
	_zustand.zustand_geaendert.connect(_bei_wechsel)
	_sperre_anwenden(_zustand.zustand())


## Bindet den Streifen an: Tipp darauf beendet den Lauf; bei reduzierter Bewegung bleibt er unsichtbar. Den Tipp nimmt eine
## eigene Fläche in Streifenbreite an: Die Karte liegt vollflächig darunter und nimmt jeden Zeiger an, `_unhandled_input`
## bekäme ihn nie.
func streifen_anbinden(streifen: Logstreifen) -> void:
	_streifen = streifen
	if _tippflaeche != null:
		_tippflaeche.queue_free()
	_tippflaeche = Control.new()
	_tippflaeche.name = &"Tippflaeche"
	_tippflaeche.set_anchors_and_offsets_preset(Control.PRESET_LEFT_WIDE)
	_tippflaeche.offset_right = ZeitrafferRegeln.STREIFEN_B
	_tippflaeche.gui_input.connect(_bei_tippflaeche)
	_streifen.add_child(_tippflaeche)
	_tippflaeche_anwenden(_zustand.zustand())
	_streifen_anwenden()


## Bindet die Leiste der EO an: unsichtbar, solange die Lauf-Sperre wirkt (AC-14).
func leiste_anbinden(leiste: Control) -> void:
	_leiste = leiste
	if not _sperre.sperre_gewechselt.is_connected(_bei_sperre):
		_sperre.sperre_gewechselt.connect(_bei_sperre)
	_bei_sperre(_sperre.wirksam())


## Bindet die Meldung „Tipp im Lauf“ der Karte ([signal Karte.tipp_im_lauf]) an.
func karte_anbinden(tipp_im_lauf: Signal) -> void:
	tipp_im_lauf.connect(karte_tipp)


## Bindet die Kartenfläche an (`func() -> Rect2`, [method Karte.kartenflaeche]): Die Karte nimmt nur in ihr Zeiger an. Ein
## Tipp darüber oder darunter, auch auf den Ort der ausgeblendeten Leiste, beendet den Lauf hier (Regel 7).
func rand_anbinden(flaeche: Callable) -> void:
	_karten_flaeche = flaeche


## Tipp auf die Karte im Lauf. true, wenn der Lauf endete.
func karte_tipp() -> bool:
	return _tipp_im_lauf()


## Setzt den wirksamen Wert „Bewegung reduzieren“ (Feld und System bereits aufgelöst). Im Lauf endet der Lauf wie bei
## einem Tipp (Zustandsmaschine).
func bewegung_reduziert_setzen(an: bool) -> void:
	_reduziert = an
	_streifen_anwenden()
	_zustand.bewegung_reduziert_setzen(an)


## Wertet eine Taste aus: Leertaste oder Escape (gedrückt, keine Wiederholung) in Lauf oder Warten beenden den Lauf.
## true, wenn die Taste verbraucht wurde.
func taste(event: InputEvent) -> bool:
	var k: InputEventKey = event as InputEventKey
	if k == null or not k.pressed or k.echo:
		return false
	if not _werte.tasten.has(k.keycode) and not _werte.tasten.has(k.physical_keycode):
		return false
	return _tipp_im_lauf()


## Wertet einen Zeiger aus: Druck einer Maustaste oder Berührung innerhalb des Streifens in Lauf oder Warten beendet den
## Lauf. Gerät und Touch-Index spielen keine Rolle. true, wenn das Ereignis verbraucht wurde.
func zeiger(event: InputEvent) -> bool:
	if _streifen == null or not _streifen.is_visible_in_tree():
		return false
	var ort: Vector2
	if event is InputEventMouseButton and (event as InputEventMouseButton).pressed:
		ort = (event as InputEventMouseButton).position
	elif event is InputEventScreenTouch and (event as InputEventScreenTouch).pressed:
		ort = (event as InputEventScreenTouch).position
	else:
		return false
	if not _streifen.get_global_rect().has_point(ort):
		return false
	return _tipp_im_lauf()


## Wertet eine Berührung außerhalb der Kartenfläche aus: Aufsetzen und Loslassen desselben Fingers mit weniger als `tipp_weg`
## dazwischen beendet den Lauf; Ziehen und weitere Finger nicht (Regel 8). true, wenn der Lauf endete.
func rand_zeiger(event: InputEvent) -> bool:
	var t: InputEventScreenTouch = event as InputEventScreenTouch
	if t == null or not _karten_flaeche.is_valid():
		return false
	if t.pressed:
		if _rand_finger < 0 and _im_lauf(_zustand.zustand()) \
				and not (_karten_flaeche.call() as Rect2).has_point(t.position):
			_rand_finger = t.index
			_rand_start = t.position
		return false
	if t.index != _rand_finger:
		return false
	_rand_finger = -1
	if t.canceled or t.position.distance_to(_rand_start) >= _werte.tipp_weg:
		return false
	return _tipp_im_lauf()


## Zahl der Ansagen des Lauf-Satzes seit [method einrichten] (Teilbeleg AC-34).
func ansagen() -> int:
	return _ansagen


func _input(event: InputEvent) -> void:
	if _zustand != null:
		rand_zeiger(event)


func _unhandled_key_input(event: InputEvent) -> void:
	if _zustand != null and taste(event):
		get_viewport().set_input_as_handled()


func _bei_tippflaeche(event: InputEvent) -> void:
	if zeiger(event):
		_tippflaeche.accept_event()


func _tippflaeche_anwenden(z: ZeitrafferZustand.Zustand) -> void:
	if _tippflaeche != null:
		_tippflaeche.mouse_filter = Control.MOUSE_FILTER_STOP if _im_lauf(z) else Control.MOUSE_FILTER_IGNORE


func _tipp_im_lauf() -> bool:
	if not _im_lauf(_zustand.zustand()):
		return false
	return _zustand.tipp()


func _bei_wechsel(alt: ZeitrafferZustand.Zustand, neu: ZeitrafferZustand.Zustand) -> void:
	_sperre_anwenden(neu)
	_tippflaeche_anwenden(neu)
	if _im_lauf(neu) and not _im_lauf(alt) and neu == _Z.LAUF:
		_ansagen_lauf_satz()
	_streifen_anwenden()


func _sperre_anwenden(z: ZeitrafferZustand.Zustand) -> void:
	_sperre.setzen(EingabeSperre.Grund.LAUF, _im_lauf(z) or z == _Z.AUFHOLEN)


func _bei_sperre(grund: EingabeSperre.Grund) -> void:
	if _leiste != null:
		_leiste.visible = grund != EingabeSperre.Grund.LAUF


func _streifen_anwenden() -> void:
	if _streifen == null:
		return
	_streifen.reduzierte_bewegung = _reduziert
	if _reduziert:
		_streifen.aus()
	_streifen.visible = not _reduziert


func _ansagen_lauf_satz() -> void:
	var satz: String = _werte.lauf_satz(_zustand.abw_s)
	if _ueber_host():
		_plattform.live_ansage(satz)
	elif _live_region != null:
		_live_region.text = satz
	else:
		return
	_ansagen += 1
	lauf_satz_gesagt.emit(satz)


func _ueber_host() -> bool:
	return _plattform != null and _plattform.lage() != null and _plattform.lage().ansage_ueber_host


static func _im_lauf(z: ZeitrafferZustand.Zustand) -> bool:
	return z == _Z.LAUF or z == _Z.WARTEN
