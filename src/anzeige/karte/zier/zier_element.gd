## Ein bewegtes Zierelement der Karte (Karte Regeln 17 und 18; Stories karte/029 bis 032): eigenes CanvasItem unter
## [method Karte.zier_ueber_meer] oder [method Karte.zier_ueber_land], im Referenzraum gebaut.
##
## Die Karte ruft [method anwenden] in jedem Zier-Bild und in jedem eigenen Bild und fragt mit [method im_bild], ob das
## Element den Zier-Takt braucht. Ob es sich bewegt, entscheidet nur [method Karte.zier_stand].
class_name KarteZierElement
extends Node2D


## Stellt das Element auf das Bild ein: Lage nach [param t], Phase [param phase] in ms, Anteil [param anteil] unter einer
## Abdeckung. Setzt nur, was sich geändert hat, denn jede Änderung löst ein Bild aus.
func anwenden(t: KarteTransform, phase: float, anteil: float, sichtbar: bool) -> void:
	if visible != sichtbar:
		visible = sichtbar
	if not sichtbar:
		return
	if position != t.versatz:
		position = t.versatz
	if scale.x != t.massstab:
		scale = Vector2.ONE * t.massstab
	_stellen(t, phase, anteil)


## `true`, wenn bei der Transformation [param t] etwas Bewegtes im Bild [param bild] (dp) liegt.
func im_bild(_t: KarteTransform, _bild: Rect2) -> bool:
	return false


# Phase und Deckkraft des Elements; nur wenn es sichtbar ist.
func _stellen(_t: KarteTransform, _phase: float, _anteil: float) -> void:
	pass
