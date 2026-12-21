## Fixture `KN_M` mit allen Zeichenarten (Karte AC-15, AC-18; Story karte/002): je Ebene 1 bis 14 mindestens ein Element im
## Referenzraum, absichtlich nicht in Zeichenfolge, mit mehreren Quellen in den Ebenen der Rümpfe. Lagen aus `KN_M`
## (Hamburg (192, 102), Rotterdam (175, 160)); Rumpflängen 14 und 22 dp, Ringstärke 1,5 dp, Route 4 dp, Schrift 12 dp.
extends RefCounted

const HAMBURG: Vector2 = Vector2(192, 102)
const ROTTERDAM: Vector2 = Vector2(175, 160)
const RUMPF_KURZ: float = 14.0
const RUMPF_LANG: float = 22.0
const RING_STAERKE: float = 1.5
const ROUTE_STAERKE: float = 4.0
const FREMD_STAERKE: float = 2.0
const SCHRIFT: float = 12.0
const RING_D: float = 12.0


static func elemente() -> Array[Zeichenliste.Element]:
	var z: Array[Zeichenliste.Element] = []
	z.append(_el(Zeichenliste.EBENE_FUEHRUNGSRING, 0, Zeichenliste.FORM_RING, [HAMBURG], RING_STAERKE, 44.0))
	z.append(_el(Zeichenliste.EBENE_FAHRENDE_EIGENE, 30, Zeichenliste.FORM_RUMPF, [Vector2(184, 130), Vector2(0, 1)], 3.0, RUMPF_LANG))
	z.append(_el(Zeichenliste.EBENE_FAHRENDE_EIGENE, 10, Zeichenliste.FORM_RUMPF, [Vector2(186, 120), Vector2(0, 1)], 3.0, RUMPF_KURZ))
	z.append(_el(Zeichenliste.EBENE_MEER, 0, Zeichenliste.FORM_FLAECHE, [Vector2.ZERO, Vector2(390, 844)], 0.0, 0.0))
	z.append(_el(Zeichenliste.EBENE_BESCHRIFTUNG, 2, Zeichenliste.FORM_TEXT, [ROTTERDAM + Vector2(10, 4)], 0.0, SCHRIFT, "Rotterdam"))
	z.append(_el(Zeichenliste.EBENE_BESCHRIFTUNG, 1, Zeichenliste.FORM_TEXT, [HAMBURG + Vector2(10, 4)], 0.0, SCHRIFT, "Hamburg"))
	z.append(_el(Zeichenliste.EBENE_HAFEN, 2, Zeichenliste.FORM_RING, [ROTTERDAM], RING_STAERKE, RING_D))
	z.append(_el(Zeichenliste.EBENE_HAFEN, 1, Zeichenliste.FORM_RING, [HAMBURG], RING_STAERKE, RING_D))
	z.append(_el(Zeichenliste.EBENE_LAND, 0, Zeichenliste.FORM_LINIE, [Vector2(150, 60), Vector2(230, 80), Vector2(210, 200)], 1.0, 0.0))
	z.append(_el(Zeichenliste.EBENE_EIGENE_ROUTEN, 7, Zeichenliste.FORM_LINIE, [HAMBURG, ROTTERDAM], ROUTE_STAERKE, 0.0))
	z.append(_el(Zeichenliste.EBENE_FREMDE_LINIEN, 4, Zeichenliste.FORM_LINIE, [ROTTERDAM, Vector2(66, 185)], FREMD_STAERKE, 0.0))
	z.append(_el(Zeichenliste.EBENE_BAHNEN, 0, Zeichenliste.FORM_LINIE, [HAMBURG, Vector2(66, 185)], 2.0, 0.0))
	z.append(_el(Zeichenliste.EBENE_STEHENDE_RUEMPFE, 5, Zeichenliste.FORM_RUMPF, [ROTTERDAM + Vector2(-12, 0), Vector2(1, 0)], 3.0, RUMPF_KURZ))
	z.append(_el(Zeichenliste.EBENE_FAHRENDE_FREMDE, 3, Zeichenliste.FORM_RUMPF, [Vector2(120, 172), Vector2(1, 0.2)], 3.0, RUMPF_KURZ))
	z.append(_el(Zeichenliste.EBENE_FAHRENDE_EIGENE, 20, Zeichenliste.FORM_RUMPF, [Vector2(188, 112), Vector2(0, 1)], 3.0, RUMPF_KURZ))
	z.append(_el(Zeichenliste.EBENE_FRACHTPUNKTE, 0, Zeichenliste.FORM_KREIS, [HAMBURG + Vector2(-14, -6)], 0.0, 4.0))
	z.append(_el(Zeichenliste.EBENE_ENGPASS, 0, Zeichenliste.FORM_KREIS, [ROTTERDAM + Vector2(0, -14)], 0.0, 8.0))
	z.append(_el(Zeichenliste.EBENE_ABDECKUNG, 0, Zeichenliste.FORM_FLAECHE, [Vector2.ZERO, Vector2(390, 844)], 0.0, 0.0))
	return z


static func _el(ebene: int, quelle: int, form: StringName, punkte: Array, strich: float, groesse: float,
		text: String = "") -> Zeichenliste.Element:
	var e: Zeichenliste.Element = Zeichenliste.Element.new()
	e.ebene = ebene
	e.quelle = quelle
	e.form = form
	e.punkte = PackedVector2Array(punkte)
	e.strich = strich
	e.groesse = groesse
	e.text = text
	return e
