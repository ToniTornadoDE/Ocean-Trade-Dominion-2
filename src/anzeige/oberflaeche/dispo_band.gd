## Dispo-Band im Kopf von Kontor und Abrechnungsbogen, solange die Kasse unter null steht (EO Regel 22, Wirtschaft AC-51;
## UX-Spec `design/ux/kontor.md`, KO6): Umriss mit Zeichen „!“ und Satz, ohne Signalfarbe. Nimmt keinen Tipp an.
class_name EoDispoBand
extends PanelContainer

var _zeile: EoHinweisZeile


## [param satz] ist der Wortlaut, [param farbe] die Farbe von Umriss, Zeichen und Satz, [param luecke] der Abstand in dp
## zum Umriss (seitlich) und zwischen Zeichen und Satz.
func _init(satz: String, farbe: Color, luecke: float) -> void:
	name = "DispoBand"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var rahmen := StyleBoxFlat.new()
	rahmen.draw_center = false
	rahmen.border_color = farbe
	rahmen.set_border_width_all(1)
	# Nur seitlich: Jede Zeile mehr nähme der Liste darunter Platz.
	rahmen.content_margin_left = luecke
	rahmen.content_margin_right = luecke
	add_theme_stylebox_override(&"panel", rahmen)
	_zeile = EoHinweisZeile.new(farbe, luecke)
	_zeile.warnung = true
	_zeile.text_setzen(satz)
	add_child(_zeile)


## Zeichen und Satz des Bands.
func zeile() -> EoHinweisZeile:
	return _zeile
