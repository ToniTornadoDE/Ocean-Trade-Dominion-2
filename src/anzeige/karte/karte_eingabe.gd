## Gesten der Karte (Karte Regeln 13 und 14; Edge Cases „Eingabe“; Game Feel; ADR-0007 §7; TR-karte-004; Story karte/007).
##
## Nur der erste Finger zählt: Sein `index` wird beim Aufsetzen gemerkt (iOS liefert IDs ungleich 0; nie Index 0 annehmen),
## alle anderen Finger werden ignoriert. Aus Touch nachgebildete Maus-Ereignisse (`InputEvent.DEVICE_ID_EMULATION`)
## verwirft die Karte, damit kein Tipp doppelt zählt; `emulate_mouse_from_touch` bleibt an (die EO braucht es).
##
## Ein Aufsetzen zählt nur streng innerhalb der Kartenfläche; auf der Grenze und in den gesperrten Rändern
## (`rand_seite`, `rand_oben` bzw. `rand_oben_band` plus Safe Area, unten die Freihaltezone) wird die ganze Geste
## verworfen. Tipp: Weg unter `tipp_weg` und Dauer unter `tipp_dauer`. Ziehen nur in der Nahsicht ab `tipp_weg`:
## Versatz = Startversatz + Fingerweg, geklemmt mit `nah_versatz`, im selben Ereignis (kein Bild Verzug) und ohne Nachlauf.
## Pinch, Doppeltipp und Langdruck haben keine eigene Wirkung; vom Doppeltipp zählt nur der erste Tipp (`doppeltipp_ms`). Die Zeit kommt aus einer injizierten Quelle.
##
## Die Dauer eines Tipps ist die Summe der Zeit zwischen Aufsetzen, Bildern ([method bild]) und Loslassen, je Abschnitt höchstens
## `tipp_bild_max_ms`: Rechnet ein Bild lange, liefert der Browser das Loslassen erst danach aus, und ein Tipp von 80 ms käme
## sonst mit über 500 ms an und ginge verloren (Tipplauf b4c7a06f, Befund 1).
class_name KarteEingabe
extends RefCounted

## Ein Tipp an [param bildpunkt] (dp, Lage beim Aufsetzen). Ein laufender Wechsel steht schon am Ende; die Bewertung
## (Treffer) gehört Story 008, im Lauf Story 014.
signal tipp(bildpunkt: Vector2)
## Der Versatz der Nahsicht folgt dem Finger (neu: [param versatz]).
signal versatz_geaendert(versatz: Vector2)

var _werte: KarteWerte = null
var _ausschnitt: KarteAusschnitt = null
var _flaeche_quelle: Callable = Callable()
var _nah_massstab_quelle: Callable = Callable()
var _zeit_quelle: Callable = Callable()
# Zeit (ms) und Lage des zuletzt gezählten Tipps; −1 vor dem ersten (Doppeltipp, Regel 14).
var _letzter_tipp_ms: int = -1
var _letzter_tipp: Vector2 = Vector2.ZERO

var _aktiv: bool = false
var _index: int = 0
var _start: Vector2 = Vector2.ZERO
# Gezählte Haltezeit (ms) des ersten Fingers und Zeit, bis zu der sie gezählt ist.
var _gehalten_ms: int = 0
var _gezaehlt_bis_ms: int = 0
var _start_versatz: Vector2 = Vector2.ZERO
var _weg_max: float = 0.0
var _zieht: bool = false


## [param flaeche_quelle] ist `func() -> Rect2` mit der Kartenfläche des aktuellen Bildes, [param nah_massstab_quelle]
## `func() -> float` mit `nah_faktor · massstab_ue`, [param zeit_quelle] `func() -> int` in ms (ungültig:
## `Time.get_ticks_msec`).
func _init(werte: KarteWerte, ausschnitt: KarteAusschnitt, flaeche_quelle: Callable, nah_massstab_quelle: Callable,
		zeit_quelle: Callable = Callable()) -> void:
	_werte = werte
	_ausschnitt = ausschnitt
	_flaeche_quelle = flaeche_quelle
	_nah_massstab_quelle = nah_massstab_quelle
	_zeit_quelle = zeit_quelle


## Ersetzt die Zeitquelle (`func() -> int` in ms); Tests laufen ohne Wanduhr.
func zeit_quelle_setzen(quelle: Callable) -> void:
	_zeit_quelle = quelle


## `true`, solange ein erster Finger aufliegt.
func aktiv() -> bool:
	return _aktiv


## `true`, solange der erste Finger die Nahsicht zieht.
func zieht() -> bool:
	return _zieht


## Meldung der Karte in jedem Bild; zählt die Haltezeit des aufliegenden Fingers weiter.
func bild() -> void:
	if _aktiv:
		_haltezeit_zaehlen()


func _haltezeit_zaehlen() -> void:
	var jetzt: int = _jetzt()
	_gehalten_ms += mini(jetzt - _gezaehlt_bis_ms, int(_werte.tipp_bild_max_ms))
	_gezaehlt_bis_ms = jetzt


## Verarbeitet [param ev]. Liefert `true`, wenn die Karte das Ereignis angenommen hat.
func verarbeiten(ev: InputEvent) -> bool:
	if ev is InputEventMouse:
		# Nachgebildete Maus aus Touch: verwerfen (ADR-0007 §7). Echte Maus nutzt die Karte nicht.
		return false
	var touch: InputEventScreenTouch = ev as InputEventScreenTouch
	if touch != null:
		return _touch(touch)
	var drag: InputEventScreenDrag = ev as InputEventScreenDrag
	if drag != null:
		return _ziehen(drag)
	return false


func _touch(t: InputEventScreenTouch) -> bool:
	if t.pressed:
		if _aktiv:
			return false
		if not _streng_innen(_flaeche_quelle.call() as Rect2, t.position):
			return false
		_aktiv = true
		_index = t.index
		_start = t.position
		_gehalten_ms = 0
		_gezaehlt_bis_ms = _jetzt()
		_start_versatz = _ausschnitt.versatz_nah
		_weg_max = 0.0
		_zieht = false
		return true
	if not _aktiv or t.index != _index:
		return false
	_aktiv = false
	_weg_max = maxf(_weg_max, t.position.distance_to(_start))
	_haltezeit_zaehlen()
	if t.canceled or _zieht:
		_zieht = false
		return true
	if _weg_max < _werte.tipp_weg and _gehalten_ms < int(_werte.tipp_dauer):
		var jetzt: int = _jetzt()
		# Doppeltipp (Regel 14, AC-35): Der erste Tipp zählt sofort; ein zweiter innerhalb von `doppeltipp_ms` und unter
		# `tipp_weg` vom gezählten entfernt wird verworfen.
		if _letzter_tipp_ms >= 0 and jetzt - _letzter_tipp_ms < int(_werte.doppeltipp_ms) \
				and _start.distance_to(_letzter_tipp) < _werte.tipp_weg:
			return true
		_letzter_tipp_ms = jetzt
		_letzter_tipp = _start
		_ausschnitt.ans_ende()
		tipp.emit(_start)
	return true


func _ziehen(d: InputEventScreenDrag) -> bool:
	if not _aktiv or d.index != _index:
		return false
	var weg: Vector2 = d.position - _start
	_weg_max = maxf(_weg_max, weg.length())
	if not _ausschnitt.nah or _weg_max < _werte.tipp_weg:
		return true
	_zieht = true
	var kf: Rect2 = _flaeche_quelle.call() as Rect2
	var s_n: float = _nah_massstab_quelle.call() as float
	var v: Vector2 = KarteFormeln.nah_versatz(_start_versatz + weg, kf, s_n)
	if v != _ausschnitt.versatz_nah:
		_ausschnitt.versatz_nah = v
		versatz_geaendert.emit(v)
	return true


func _jetzt() -> int:
	return _zeit_quelle.call() as int if _zeit_quelle.is_valid() else Time.get_ticks_msec()


# Die Grenze gehört dem Rand: nur streng innerhalb der Fläche (nicht `Rect2.has_point`, das Kanten links und oben einschließt).
static func _streng_innen(r: Rect2, p: Vector2) -> bool:
	return r.has_area() and p.x > r.position.x and p.x < r.end.x and p.y > r.position.y and p.y < r.end.y
