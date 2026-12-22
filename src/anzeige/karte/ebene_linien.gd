## Routen in der Zeichenliste: eigene Linien auf Ebene 4, fremde Linien (auch die der KI-Reederei) auf Ebene 3 (Karte
## Regeln 1 und 8; KI-Reederei AC-46, Karte AC-26; Story karte/004).
##
## Fremde Linien tragen Fremd 1 (`fremd_1`, `#9C9888`) mit `fremd_strich` 2 dp und kein Zeichen einer Entscheidung: keine
## Ringe, Stundenmarken, Messing, Nachweislinie oder Engpass-Marke. Engpass, Prognose und Nachweis liest die Karte nur für
## den Besitzer des Spielers (Regel 1); [method zeichen_erlaubt] ist die eine Stelle, an der spätere Zeichen das prüfen.
class_name EbeneLinien
extends RefCounted


## Eine Linie, wie die Karte sie aus der Lesesicht von Liniennetz und Takt liest.
class Route extends RefCounted:
	var quelle: int = 0
	var besitzer: int = 0
	## Hafenfolge in Richtung Hin.
	var haefen: Array[int] = []
	## Abfahrten je Tag, Takt in s und Schiffsbedarf der aktuellen Stufe aus der Lesesicht (−1 ohne Wert; Taktringe und
	## Stundenmarken, Story 017).
	var abfahrten_je_tag: int = -1
	var takt_s: int = -1
	var schiffe_bedarf: int = -1


## `true`, wenn die Karte für eine Linie von [param besitzer] Zeichen einer Entscheidung (Ringe, Stundenmarken, Engpass,
## Prognose, Nachweis) zeichnen darf: nur für den Spieler [param spieler] (Regel 1, AC-26).
static func zeichen_erlaubt(besitzer: int, spieler: int) -> bool:
	return besitzer == spieler


## Baut je Linie eine Polylinie über alle Abschnitte. [param bogen_quelle] ist `func(von: int, nach: int) ->
## PackedVector2Array` im Referenzraum (leer ohne Darstellungsdaten: dann die Gerade), [param hafen_lage] ist
## `func(hafen: int) -> Variant` mit `Vector2` oder `null` (ein Abschnitt mit fehlendem Hafen entfällt).
static func bauen(linien: Array[Route], spieler: int, hausfarbe: Color, werte: KarteWerte, bogen_quelle: Callable,
		hafen_lage: Callable) -> Array[Zeichenliste.Element]:
	var aus: Array[Zeichenliste.Element] = []
	for li: Route in linien:
		var eigen: bool = li.besitzer == spieler
		for i: int in range(1, li.haefen.size()):
			var punkte: PackedVector2Array = _abschnitt(li.haefen[i - 1], li.haefen[i], bogen_quelle, hafen_lage)
			if punkte.size() < 2:
				continue
			var el: Zeichenliste.Element = Zeichenliste.Element.new()
			el.ebene = Zeichenliste.EBENE_EIGENE_ROUTEN if eigen else Zeichenliste.EBENE_FREMDE_LINIEN
			el.quelle = li.quelle
			el.form = Zeichenliste.FORM_LINIE
			el.punkte = punkte
			el.strich = werte.eigene_strich if eigen else werte.fremd_strich
			el.farbe = hausfarbe if eigen else werte.fremd_1
			aus.append(el)
	return aus


## Polylinie der ganzen Route [param li] im Referenzraum: alle Abschnitte hintereinander (Nachweis-Bahn, Story 015).
static func polylinie(li: Route, bogen_quelle: Callable, hafen_lage: Callable) -> PackedVector2Array:
	var aus: PackedVector2Array = PackedVector2Array()
	for i: int in range(1, li.haefen.size()):
		var punkte: PackedVector2Array = _abschnitt(li.haefen[i - 1], li.haefen[i], bogen_quelle, hafen_lage)
		if punkte.size() < 2:
			continue
		if not aus.is_empty() and aus[aus.size() - 1].is_equal_approx(punkte[0]):
			punkte = punkte.slice(1)
		aus.append_array(punkte)
	return aus


static func _abschnitt(von: int, nach: int, bogen_quelle: Callable, hafen_lage: Callable) -> PackedVector2Array:
	var bogen: PackedVector2Array = bogen_quelle.call(von, nach) as PackedVector2Array
	if bogen.size() >= 2:
		return bogen
	var a: Variant = hafen_lage.call(von)
	var b: Variant = hafen_lage.call(nach)
	if not (a is Vector2) or not (b is Vector2):
		return PackedVector2Array()
	return KarteBogen.gerade(a as Vector2, b as Vector2)
