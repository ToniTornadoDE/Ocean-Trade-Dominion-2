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
class_name ErgebniskartenSheet
extends VBoxContainer

## Tipp auf die Karte Nummer [param index] (Reihenfolge der Log-Positionen des Treffers); nur Karten mit Kerbe melden.
## Nachweis Regel 4 „Liste → Karte“ verlangt danach, die Bahn auf der Karte zu zeigen; dafür fehlt noch ein Ruf der Karte.
signal karte_angetippt(index: int)

var _werte: ErgebniskarteWerte
var _leser: Callable
var _karten: Array[Ergebniskarte] = []
var _gebaut: bool = false


## Baut das leere Sheet mit [param werte] (Farben und Größen der Ergebniskarte) und dem Leser [param leser]
## (`func(snapshot: Snapshot) -> Array[Ergebniskarte.Daten]`); ungültig: das Sheet bleibt leer.
func _init(werte: ErgebniskarteWerte, leser: Callable) -> void:
	_werte = werte
	_leser = leser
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
	for i: int in daten.size():
		var karte: Ergebniskarte = Ergebniskarte.new(_werte, daten[i] as Ergebniskarte.Daten)
		karte.name = StringName("Ergebniskarte%d" % i)
		if karte.ist_antippbar():
			karte.gui_input.connect(_auf_eingabe.bind(i))
		rolle.inhalt().add_child(karte)
		_karten.append(karte)


## Die gebauten Karten in der Reihenfolge des Treffers.
func karten() -> Array[Ergebniskarte]:
	return _karten


# Meldet einen Tipp (Maus links oder Berührung, jeweils beim Drücken) auf die Karte [param index].
func _auf_eingabe(ereignis: InputEvent, index: int) -> void:
	var tipp: bool = false
	if ereignis is InputEventMouseButton:
		var m: InputEventMouseButton = ereignis
		tipp = m.pressed and m.button_index == MOUSE_BUTTON_LEFT
	elif ereignis is InputEventScreenTouch:
		tipp = (ereignis as InputEventScreenTouch).pressed
	if tipp:
		karte_angetippt.emit(index)
