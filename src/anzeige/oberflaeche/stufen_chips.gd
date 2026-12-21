## Stufen-Chips für Beträge (EO Story 012; GDD Entscheidungs-Oberfläche Regel 13, AC-18; Wirtschaft UI Requirements;
## UX `interaction-patterns.md` E4; TR-oberflaeche-009).
##
## Beträge wählt der Spieler nur über Chips, nie über ein Textfeld (Control Manifest, Presentation: Textfeld für Beträge
## verboten). Die statischen Funktionen rechnen Stufen und Anzeige wie Wirtschaft (UI Requirements): Stufe =
## `rund_div(basis · p, 100)` auf Rohzahlen, Anzeige = `rund_div(roh, skala)` ohne Nachkommastellen. Der Knoten zeichnet
## eine Reihe aus Knöpfen; Wahl und Sperre hält der [KommandoWeg] des Sheets, der Knoten zeigt sie nur.
class_name StufenChips
extends HBoxContainer

## Ein Chip wurde getippt ([param index] in Anzeigereihenfolge).
signal getippt(index: int)

# Teiler der Prozentangabe in der Stufenformel (`rund_div(basis · p, 100)`, Wirtschaft UI Requirements).
const _PROZENT: int = 100

var _chips: Array[Button] = []


## Stufen zu [param basis] (Rohzahl, unter 0 wie 0) für [param prozente] in Anzeigereihenfolge.
static func stufen(basis: int, prozente: Array[int]) -> Array[int]:
	var b: int = maxi(basis, 0)
	var aus: Array[int] = []
	var fehler := Fehlerzaehler.new()
	for p: int in prozente:
		aus.append(Festkomma.rund_div(b * p, _PROZENT, fehler))
	return aus


## Anzeigebetrag der Rohzahl [param roh] bei [param skala] (Halbe von null weg).
static func anzeige(roh: int, skala: int) -> int:
	return Festkomma.rund_div(roh, skala, Fehlerzaehler.new())


## Anzeigetext der Rohzahl [param roh]: ganze Geld mit [param trenner] je drei Stellen (36 000).
static func betrag_text(roh: int, skala: int, trenner: String) -> String:
	var wert: int = anzeige(roh, skala)
	var ziffern: String = str(absi(wert))
	var aus: String = ""
	while ziffern.length() > 3:
		aus = trenner + ziffern.right(3) + aus
		ziffern = ziffern.left(ziffern.length() - 3)
	return ("-" if wert < 0 else "") + ziffern + aus


## Rechtecke von [param anzahl] Chips der Höhe [param chip_h] mit [param luecke] in [param feld], um [param oben]
## unter dessen Oberkante (unter dem Feldnamen).
static func rechtecke(feld: Rect2, oben: float, chip_h: float, luecke: float, anzahl: int) -> Array[Rect2]:
	var liste: Array[Rect2] = []
	if anzahl <= 0:
		return liste
	var b: float = (feld.size.x - float(anzahl - 1) * luecke) / float(anzahl)
	for i: int in anzahl:
		liste.append(Rect2(feld.position.x + float(i) * (b + luecke), feld.position.y + oben, b, chip_h))
	return liste


## Baut die Reihe neu mit je einem Chip pro Text in [param texte], Höhe [param chip_h] und Abstand [param luecke].
func einrichten(texte: PackedStringArray, chip_h: float, luecke: float) -> void:
	for kind: Node in get_children():
		remove_child(kind)
		kind.queue_free()
	_chips.clear()
	add_theme_constant_override(&"separation", int(luecke))
	for i: int in texte.size():
		var c := Button.new()
		c.name = "Stufe_%d" % i
		c.text = texte[i]
		c.toggle_mode = true
		c.focus_mode = Control.FOCUS_ALL
		c.custom_minimum_size = Vector2(0.0, chip_h)
		c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		c.pressed.connect(func() -> void: getippt.emit(i))
		_chips.append(c)
		add_child(c)


## Zeigt [param gewaehlt] (Index oder -1) und je Chip die Sperre aus [param gesperrt].
func zeigen(gewaehlt: int, gesperrt: Array[bool]) -> void:
	for i: int in _chips.size():
		_chips[i].set_pressed_no_signal(i == gewaehlt)
		_chips[i].disabled = i < gesperrt.size() and gesperrt[i]


## Anzahl der Chips.
func anzahl() -> int:
	return _chips.size()


## Chip [param index] (für Tests und Fokusführung).
func chip(index: int) -> Button:
	return _chips[index]
